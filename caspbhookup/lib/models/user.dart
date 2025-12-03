import 'package:isar/isar.dart';

part 'user.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement; // Isar's required primary key
  
  @Index(unique: true)
  late String mongoId; // This stores the MongoDB _id as a string
  
  // Basic fields
  late String name;
  late String email;
  late String phone;
  late String nationality; // Non-editable
  String? token;
  String? img;
  String? location;
  String? about;
  int? age;
  String? gender; // Non-editable
  
  // New fields
  String? dob; // Date of birth - Non-editable
  
  // Preference fields
  String? lookingFor; // Male, Female, Other
  int? minAge; // Minimum age preference
  int? maxAge; // Maximum age preference
  String? locationPreference; // Anywhere, My Country, Within My Location
  
  // Hobbies
  String? hobbiesDescription; // Short description of hobbies
  List<String>? hobbiesList; // List of hobbies
  
  // Interests
  String? interestsDescription; // Short description of interests
  List<String>? interestsList; // List of interests
  
  // Photos
  List<String>? photos; // List of photo URLs (minimum 4)
  
  User();
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User()
      ..mongoId = json['id']?.toString() ?? json['_id']?.toString() ?? ''
      ..name = json['name'] ?? ''
      ..email = json['email'] ?? ''
      ..phone = json['phone'] ?? ''
      ..nationality = json['nationality'] ?? ''
      ..token = json['token']
      ..img = json['img']
      ..location = json['location']
      ..about = json['about']
      ..age = json['age'] is int
          ? json['age']
          : int.tryParse(json['age']?.toString() ?? '')
      ..gender = json['gender']
      ..dob = json['dob']
      ..lookingFor = json['lookingFor']
      ..minAge = json['minAge'] is int
          ? json['minAge']
          : int.tryParse(json['minAge']?.toString() ?? '')
      ..maxAge = json['maxAge'] is int
          ? json['maxAge']
          : int.tryParse(json['maxAge']?.toString() ?? '')
      ..locationPreference = json['locationPreference']
      ..hobbiesDescription = json['hobbiesDescription']
      ..hobbiesList = json['hobbiesList'] != null
          ? List<String>.from(json['hobbiesList'])
          : null
      ..interestsDescription = json['interestsDescription']
      ..interestsList = json['interestsList'] != null
          ? List<String>.from(json['interestsList'])
          : null
      ..photos = json['photos'] != null
          ? List<String>.from(json['photos'])
          : null;
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': mongoId,
      'name': name,
      'email': email,
      'phone': phone,
      'nationality': nationality,
      'token': token,
      'img': img,
      'location': location,
      'about': about,
      'age': age,
      'gender': gender,
      'dob': dob,
      'lookingFor': lookingFor,
      'minAge': minAge,
      'maxAge': maxAge,
      'locationPreference': locationPreference,
      'hobbiesDescription': hobbiesDescription,
      'hobbiesList': hobbiesList,
      'interestsDescription': interestsDescription,
      'interestsList': interestsList,
      'photos': photos,
    };
  }
}
