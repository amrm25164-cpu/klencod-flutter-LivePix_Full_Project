import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class LivePixApp extends StatelessWidget {
  const LivePixApp({super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFC9A227);
    return MaterialApp(
      title: 'LivePix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: Color(0xFFF4EFE3),
          surface: Color(0xFF19191D),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
