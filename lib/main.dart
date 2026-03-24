import 'package:flutter/material.dart';

import 'features/game/presentation/pages/home_page.dart';

void main() {
  runApp(const FourIdiomsApp());
}

class FourIdiomsApp extends StatelessWidget {
  const FourIdiomsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '四字熟語1分チャレンジ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF6B6B)),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
      ),
      home: const HomePage(),
    );
  }
}
