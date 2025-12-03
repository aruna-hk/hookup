import 'package:http/http.dart' as http;

class ChatApi {
  // Replace with your relay node backend URL
  static const String backendUrl = "http://192.168.43.124:8000/api/chat";

  static Future<void> sendMessage(String chatId, String ciphertext) async {
    await http.post(
      Uri.parse('$backendUrl/send'),
      body: {
        "chatId": chatId,
        "ciphertext": ciphertext,
      },
    );
  }

  // You should also implement a method to fetch new messages from relay
  static Future<List<Map<String, dynamic>>> fetchMessages(String chatId) async {
    final resp = await http.get(Uri.parse('$backendUrl/messages/$chatId'));
    // Parse and return as list of encrypted messages
    // ...
    return [];
  }
}
