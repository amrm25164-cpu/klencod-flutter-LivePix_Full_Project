import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class LivePixApp extends StatelessWidget {
  const LivePixApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF111318);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LivePix',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8C7CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
