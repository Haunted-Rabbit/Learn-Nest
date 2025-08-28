import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // Make sure this file exists

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learn Nest',
      debugShowCheckedModeBanner: false, //Hides debug ribbon
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const SplashScreen(), // <-- Your splash screen comes first
    );
  }
}
