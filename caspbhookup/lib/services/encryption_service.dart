import 'package:encrypt/encrypt.dart';

class EncryptionService {
  // In production, you need per-chat/session keys, and a secure key exchange!
  static final _key = Key.fromUtf8('your32lengthsupersecretnooneknows!');

  static Future<String> encryptMessage(String plain, String chatId) async {
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(_key));
    final encrypted = encrypter.encrypt(plain, iv: iv);
    return encrypted.base64;
  }

  static Future<String> decryptMessage(String ciphertext, String chatId) async {
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(_key));
    return encrypter.decrypt64(ciphertext, iv: iv);
  }
}
