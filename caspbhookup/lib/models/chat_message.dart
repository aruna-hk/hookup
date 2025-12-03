import 'package:isar/isar.dart';

part 'chat_message.g.dart';

@Collection()
class ChatMessage {
  Id id = Isar.autoIncrement;
  late String chatId;
  late bool fromMe;
  late String ciphertext;
  late DateTime time;

  ChatMessage({
    required this.chatId,
    required this.fromMe,
    required this.ciphertext,
    required this.time,
  });
}
