import 'package:flutter/material.dart';

/// CupertinoColors.systemBlue의 라이트 모드 값 (앱은 라이트 모드만 쓴다).
const Color _iosSystemBlue = Color(0xFF007AFF);

/// 앱 공용 테마. 지정하지 않으면 Material 3 기본 primary(보라)가 다이얼로그 버튼 등에 칠해진다.
final ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _iosSystemBlue, primary: _iosSystemBlue),
);
