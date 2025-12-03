// controllers/suitsController.js
const User = require('../models/userModel');
const mongoose = require('mongoose');

/**
 * Get suits (potential matches) for the current user.
 *
 * Behavior changes (per your request):
 * - After fetching the current user, we fetch candidate users using the base filters
 *   (exclude self, liked/passed, gender, age and optional zone/nationality).
 * - We then compute a simple "match score" for each candidate based on:
 *     - location match (case-insensitive compare when zone is 'within my location')
 *     - hobbies overlap (case-insensitive)
 *     - interests overlap (case-insensitive)
 * - Candidates are normalized (lowercased & trimmed) for string comparisons.
 * - We sort candidates by score (desc) and return the top `limit`.
 * - We include `score` on each returned suit so you can tune weights or show relevance.
 */
exports.getSuits = async (req, res) => {
  console.log('getting suits ............');
  try {
    // Defensive auth check
    if (!req.user || !req.user._id) {
      return res.status(401).json({ message: 'Unauthorized: user not found on request' });
    }

    const userId = req.user._id.toString();
    const { lastId, limit = 3 } = req.query;
    const parsedLimit = Math.max(parseInt(limit, 10) || 3, 1);

    // Get current user's preferences
    const currentUser = await User.findById(userId).lean();

    if (!currentUser) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Helper: normalize strings
    const normalize = (s) => (typeof s === 'string' ? s.trim().toLowerCase() : '');

    // Helper: normalize array of strings (filter falsy)
    const normalizeArray = (arr) => {
      if (!Array.isArray(arr)) return [];
      return arr
        .map((x) => (typeof x === 'string' ? x.trim().toLowerCase() : String(x).trim().toLowerCase()))
        .filter(Boolean);
    };

    // Derive user's selected hobbies/interests
    const userHobbies = normalizeArray(currentUser.selectedHobbies || currentUser.hobbies || []);
    const userInterests = normalizeArray(currentUser.selectedInterests || currentUser.interests || []);
    const userLocationNorm = normalize(currentUser.location);
    const userZone = currentUser.zone;

    console.log("filters......................................");
    console.log(userHobbies);
    console.log(userInterests);
    console.log(userLocationNorm);
    console.log(userZone);
    console.log("filters......................................");

    // Build excluded ids array (exclude self + liked + passed)
    const excludedIds = [
      mongoose.Types.ObjectId(userId),
      ...((currentUser.likedUsers || []).map((id) => mongoose.Types.ObjectId(id))),
      ...((currentUser.passedUsers || []).map((id) => mongoose.Types.ObjectId(id)))
    ].filter(Boolean);

    // Base exclusion query (only exclude self and interacted users)
    const baseExclusion = {
      _id: { $nin: excludedIds }
    };

    // Add pagination to base query
    if (lastId && lastId !== '0' && mongoose.Types.ObjectId.isValid(lastId)) {
      baseExclusion._id.$lt = mongoose.Types.ObjectId(lastId);
    }

    const candidateFetchLimit = Math.min(Math.max(parsedLimit * 5, parsedLimit), 100);

    // STAGE 1: Try with full preference filters
    let preferenceQuery = {
      ...baseExclusion,
      gender: { $in: currentUser.lookingFor || [] },
      age: {
        $gte: currentUser.agePreference?.min ?? 18,
        $lte: currentUser.agePreference?.max ?? 100
      }
    };

    console.log(preferenceQuery);
    // Zone filter
    if (currentUser.zone === 'My Country' && currentUser.nationality) {
      preferenceQuery.nationality = currentUser.nationality;
    }

    let candidates = await User.find(preferenceQuery)
      .select('name age gender location about gallery img hobbies interests nationality')
      .limit(candidateFetchLimit)
      .sort({ _id: -1 })
      .lean();

    console.log("filtered by gender, age and nationality.................");
    console.log(preferenceQuery);
    console.log(candidates);

    // STAGE 2: If no matches with preferences, get ALL users (excluding only self and interacted)
    if (candidates.length === 0) {
      console.log('Stage 2: No preference matches. Fetching ALL available users...');
      
      candidates = await User.find(baseExclusion)
        .select('name age gender location about gallery img hobbies interests nationality')
        .limit(candidateFetchLimit)
        .sort({ _id: -1 })
        .lean();
      
      console.log(`Stage 2 (all users): Found ${candidates.length} candidates`);
    }

    // STAGE 3: If still empty and we have lastId, it might be pagination issue - try without lastId
    if (candidates.length === 0 && lastId && lastId !== '0') {
      console.log('Stage 3: Pagination might have exhausted results. Trying from start...');
      
      const freshQuery = {
        _id: { $nin: excludedIds }
      };
      
      candidates = await User.find(freshQuery)
        .select('name age gender location about gallery img hobbies interests nationality')
        .limit(candidateFetchLimit)
        .sort({ _id: -1 })
        .lean();
      
      console.log(`Stage 3 (fresh query): Found ${candidates.length} candidates`);
    }

    // Score candidates if we have any
    let scoredCandidates = [];
    
    if (candidates.length > 0) {
      // Scoring weights
      const WEIGHTS = {
        perfectMatch: 10,     // Gender + Age match
        genderMatch: 5,       // Gender match only
        ageMatch: 3,          // Age match only
        location: 3,          // Location match
        interest: 2,          // Per matching interest
        hobby: 1              // Per matching hobby
      };

      scoredCandidates = candidates.map((cand) => {
        let score = 0;

        // Normalize candidate fields
        const candLocationNorm = normalize(cand.location);
        const candHobbies = normalizeArray(cand.hobbies || []);
        const candInterests = normalizeArray(cand.interests || []);

        // Gender match scoring
        const genderMatches = (currentUser.lookingFor || []).includes(cand.gender);
        if (genderMatches) score += WEIGHTS.genderMatch;

        // Age match scoring
        const ageInRange = cand.age >= (currentUser.agePreference?.min ?? 18) && 
                           cand.age <= (currentUser.agePreference?.max ?? 100);
        if (ageInRange) score += WEIGHTS.ageMatch;

        // Perfect match bonus (gender + age)
        if (genderMatches && ageInRange) {
          score += WEIGHTS.perfectMatch;
        }

        // Location matching
        if (userZone === 'within my location' && userLocationNorm && candLocationNorm) {
          if (candLocationNorm.includes(userLocationNorm) || userLocationNorm.includes(candLocationNorm)) {
            score += WEIGHTS.location;
          }
        } else if (userZone === 'My Country' && currentUser.nationality && cand.nationality === currentUser.nationality) {
          score += WEIGHTS.location;
        }

        // Hobbies overlap
        const hobbyOverlap = userHobbies.length > 0
          ? candHobbies.filter((h) => userHobbies.includes(h)).length
          : 0;

        // Interests overlap
        const interestOverlap = userInterests.length > 0
          ? candInterests.filter((i) => userInterests.includes(i)).length
          : 0;

        score += hobbyOverlap * WEIGHTS.hobby;
        score += interestOverlap * WEIGHTS.interest;

        return {
          ...cand,
          score,
          _meta: {
            genderMatches,
            ageInRange,
            hobbyOverlap,
            interestOverlap
          }
        };
      });

      // Sort by score desc (best matches first), then by _id desc (newest first)
      scoredCandidates.sort((a, b) => {
        if (b.score !== a.score) return b.score - a.score;
        return b._id.toString().localeCompare(a._id.toString());
      });
    }

    // Take top results
    const top = scoredCandidates.slice(0, parsedLimit);

    // Determine if there are more results available
    let hasMore = false;
    if (top.length > 0) {
      const lastReturnedId = top[top.length - 1]._id;
      const moreQuery = { 
        _id: { 
          $nin: excludedIds, 
          $lt: lastReturnedId 
        } 
      };
      
      const moreCount = await User.countDocuments(moreQuery);
      hasMore = moreCount > 0;
      
      console.log(`More users available: ${hasMore} (${moreCount} users remaining)`);
    }

    const newLastId = top.length > 0 ? top[top.length - 1]._id.toString() : null;

    console.log(`✅ Returning ${top.length} suits, hasMore: ${hasMore}`);

    // Return suits (remove internal _meta, optionally keep score for debugging)
    res.json({
      success: true,
      suits: top.map(({ _meta, score, ...rest }) => ({
        ...rest,
        // Include score in development for debugging
        ...(process.env.NODE_ENV === 'development' && { score })
      })),
      hasMore,
      lastId: newLastId,
      count: top.length
    });
  } catch (error) {
    console.error('❌ Error fetching suits:', error);
    res.status(500).json({ 
      success: false,
      message: 'Server error', 
      error: error.message 
    });
  }
};

exports.likeUser = async (req, res) => {
  try {
    const userId = req.user._id;
    const { targetUserId } = req.body;

    const currentUser = await User.findById(userId);
    const targetUser = await User.findById(targetUserId);

    if (!targetUser) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Add to liked users
    if (!currentUser.likedUsers) currentUser.likedUsers = [];
    if (!currentUser.likedUsers.includes(targetUserId)) {
      currentUser.likedUsers.push(targetUserId);
    }

    // Check if it's a match (mutual like)
    const isMatch = targetUser.likedUsers?.includes(userId.toString());

    await currentUser.save();

    res.json({
      success: true,
      isMatch,
      message: isMatch ? 'It\'s a match!' : 'Like sent'
    });
  } catch (error) {
    console.error('Error liking user:', error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};

exports.passUser = async (req, res) => {
  try {
    const userId = req.user._id;
    const { targetUserId } = req.body;

    const currentUser = await User.findById(userId);

    if (!currentUser.passedUsers) currentUser.passedUsers = [];
    if (!currentUser.passedUsers.includes(targetUserId)) {
      currentUser.passedUsers.push(targetUserId);
    }

    await currentUser.save();

    res.json({ success: true, message: 'User passed' });
  } catch (error) {
    console.error('Error passing user:', error);
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};
