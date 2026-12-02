import 'package:flutter/material.dart';

import 'camera_page.dart';

void main() => runApp(const GlowGuideApp());

class GlowGuideApp extends StatelessWidget {
  const GlowGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlowGuide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC06A54)),
      ),
      home: const CameraPage(),
    );
  }
}
