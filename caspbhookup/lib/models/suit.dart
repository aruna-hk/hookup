import 'package:isar/isar.dart';

part 'suit.g.dart';

@collection
class Suit {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String mongoId;

  late String name;
  
  late String img;
  
  late String location;
  
  late String about;
  
  int? age;
  
  late String gender;
  
  // Lists for gallery, hobbies, and interests
  List<String> gallery = [];
  
  List<String> hobbies = [];
  
  List<String> interests = [];
  
  // Timestamp for managing storage (used for cleanup)
  late DateTime fetchedAt;

  Suit() {
    mongoId = '';
    name = '';
    img = '';
    location = '';
    about = '';
    gender = '';
    fetchedAt = DateTime.now();
  }
}
