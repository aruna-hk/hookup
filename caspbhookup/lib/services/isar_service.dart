import 'package:isar/isar.dart';
import '../models/chat_message.dart';
import '../models/user.dart';
class IsarService {
  final Isar _isar;
  IsarService(this._isar);
  
  Future<void> removeCurrentUser() async {
    // This assumes you want to delete all users. Adjust as needed.
    await _isar.writeTxn(() async {
      await _isar.users.clear();
    });
  }
  
  Future<User?> getCurrentUser() async {
    return await _isar.users.where().findFirst();
  }

  Future<void> saveMessage(ChatMessage msg) async {
    await _isar.writeTxn(() async {
      await _isar.chatMessages.put(msg);
    });
  }

  Future<List<ChatMessage>> getMessages(String chatId) async {
    return await _isar.chatMessages
        .filter()
        .chatIdEqualTo(chatId)
        .sortByTime()
        .findAll();
  }

  Future<List<ChatMessage>> getAllMessages() async {
    return await _isar.chatMessages.where().findAll();
  }
}
