import 'package:isar/isar.dart';
import '../models/user.dart';
import '../main.dart'; // where you initialized isar

Future<void> saveUser(User user) async {
  await isar.writeTxn(() async {
    await isar.users.clear(); // remove previous user, single-user app
    await isar.users.put(user);
  });
}

Future<User?> getUser() async {
  return await isar.users.where().findFirst();
}
