const USE_MOCK = false;
const PAGE_SIZE = 15;

const jwt = require('jsonwebtoken');
const redis = require('redis');
const client = redis.createClient({ url: process.env.REDIS_URL });
if (!USE_MOCK) client.connect();

function getMockSuits(userId, lastId = '0', pageSize = PAGE_SIZE) {
  // Each user has 100 mock suits
  const TOTAL = 100;
  let startIdx = lastId === '0' ? 1 : parseInt(lastId.split('-')[0], 10) + 1;
  let suits = [];
  let endIdx = Math.min(startIdx + pageSize - 1, TOTAL);

  for (let i = startIdx; i <= endIdx; i++) {
    suits.push({
      id: `${i}-0`,
      name: `Mock Suit #${i} for user ${userId}`,
      location: 'Nairobi',
      img: 'https://randomuser.me/api/portraits/men/99.jpg',
      about: 'This is a mock profile.',
      gallery: [
        'https://images.unsplash.com/photo-1517841905240-472988babdf9',
        'https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91'
      ]
    });
  }

  return {
    suits,
    nextId: suits.length > 0 ? suits[suits.length - 1].id : lastId,
    hasMore: endIdx < TOTAL
  };
}

exports.pager = async (req, res) => {
  //try {
    // JWT Authentication (required in both mock & real)
    const authHeader = req.headers.authorization || req.headers.Authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Missing or invalid Authorization header' });
    }
    const token = authHeader.split(' ')[1];
    let decoded;
    try {
      decoded = jwt.verify(token, process.env.JWT_SECRET || "hk$$caspb");
    } catch (err) {
      return res.status(401).json({ error: 'Invalid or expired token' });
    }
    const userId = decoded.id || decoded._id || decoded.userId || "demo-user";
    const lastId = req.query.lastId || '0';

    if (USE_MOCK) {
      const mockPage = getMockSuits(userId, lastId, PAGE_SIZE);
      return res.json(mockPage);
    }

    // Real Redis stream paging (per-user stream)
    const userStream = `suits-stream:${userId}`;
    console.log(userStream);
    const entries = await client.xRead(
      { key: userStream, id: lastId },
      { COUNT: PAGE_SIZE, BLOCK: 0 }
    );
    //console.log(entries[0].messages);
    let suits = [];
    let nextId = lastId;
    //if (entries && entries.length > 0) {
      //for (const [stream, messages] of entries) {
        for ( stream of entries[0].messages) {
          let obj = {};
	  obj = { ...stream.message };
          obj.id = stream.id;
          //for (let i = 0; i < fields.length; i += 2) {
            //obj[fields[i]] = fields[i + 1];
          //}
          //if (obj.gallery) {
            //try { obj.gallery = JSON.parse(obj.gallery); } catch {}
          //}
          //obj.id = id;
          suits.push(obj);
          nextId = stream.id;
        }
      //}
    //}
    console.log(suits);
    res.json({
      suits,
      nextId: suits.length > 0 ? nextId : lastId,
      hasMore: suits.length === PAGE_SIZE,
    });
  /*} catch (e) {
    res.status(500).json({ error: e.message });
  }*/
};
