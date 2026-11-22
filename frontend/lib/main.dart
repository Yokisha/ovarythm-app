import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'userprovider.dart';
import 'GoogleSignInService.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:my_flutter_app/login.dart';
import 'package:my_flutter_app/register.dart';
import 'package:my_flutter_app/mainPage.dart';
import 'package:my_flutter_app/chatbot.dart';
import 'package:my_flutter_app/details.dart';
import 'package:my_flutter_app/askdetails.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.nunitoSansTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      initialRoute: FirebaseAuth.instance.currentUser != null ? 'login' : 'login',
      routes: {
        'login': (context) => Mylogin(),
        'register': (context) => MyRegister(),
        'mainPage': (context) => MainPage(),
        'chatbot': (context) => ChatbotScreen(),
        'details': (context) => Details(details: {}, documentId: '',),
        'askDetails': (context) => AskDetails(),
      },
    );
  }
}
