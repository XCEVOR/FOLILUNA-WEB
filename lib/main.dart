import 'package:flutter/material.dart';

const String appVersion = '0.1.0';

void main() {
  runApp(const FolilunaApp());
}

class FolilunaApp extends StatelessWidget {
  const FolilunaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FOLILUNA',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3D5A80), useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FOLILUNA')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'FOLILUNA 웹앱 $appVersion\n로그인과 목록은 다음 단계에서 추가합니다.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
