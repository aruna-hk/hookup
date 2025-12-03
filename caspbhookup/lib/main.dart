import 'package:flutter/material.dart';
import 'pages/start_page.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'models/user.dart';
import 'models/chat_message.dart';
import 'services/isar_service.dart';
import 'pages/home_page.dart';
import 'pages/chat_list_page.dart';

late final Isar isar;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  isar = await Isar.open(
    [UserSchema, ChatMessageSchema],
    directory: dir.path,
  );
  final isarService = IsarService(isar);

  runApp(CasbLoveApp(isarService: isarService));
}

class CasbLoveApp extends StatelessWidget {
  final IsarService isarService;
  const CasbLoveApp({Key? key, required this.isarService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'casbLove',
      theme: ThemeData(
        fontFamily: 'Roboto',
        primarySwatch: Colors.red,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => StartPage(isarService: isarService),
        '/home': (context) => HomePage(isarService: isarService),
        '/chats': (context) => ChatListPage(/*isarService: isarService*/)
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
