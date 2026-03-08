import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const beige = Color(0xFFF7EFE6);
    return MaterialApp(
      title: 'th3_flutter',
      theme: ThemeData(
        scaffoldBackgroundColor: beige,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFDCC8B6),
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        cardColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFDCC8B6)),
        useMaterial3: false,
      ),
      home: const HomePage(),
    );
  }
}
