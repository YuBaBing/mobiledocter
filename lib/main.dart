import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main() {
  runApp(const BodyAIApp());
}

/// 앱 루트 위젯.
/// 전역 테마 및 초기 라우트(SplashScreen)를 설정한다.
class BodyAIApp extends StatelessWidget {
  const BodyAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BodyAI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,  // 다크 테마 전역 적용
      home: const SplashScreen(), // 앱 진입점
    );
  }
}