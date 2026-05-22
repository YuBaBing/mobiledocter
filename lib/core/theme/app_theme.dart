import 'package:flutter/material.dart';

/// 앱 디자인 시스템을 관리하는 스타일 클래스
class AppTheme {

  /// 표준 카드 레이아웃 스타일
  static final BoxDecoration cardDecoration = BoxDecoration(
    color: const Color(0xFF2C2C2C),
    borderRadius: BorderRadius.circular(12),
  );

  /// 주의(Alert) 영역 강조 스타일
  static final BoxDecoration alertDecoration = BoxDecoration(
    color: const Color(0x1AFFB300),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0x4DFFB300)),
  );

  /// 다크 모드 테마 구성
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF1E1E1E),
      primaryColor: const Color(0xFF1976D2),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF1976D2),
        secondary: Color(0xFF1E1E1E),
        surface: Color(0xFF2C2C2C),
      ),
    );
  }
}