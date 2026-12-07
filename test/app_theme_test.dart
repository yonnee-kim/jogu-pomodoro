import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/app_theme.dart';

void main() {
  test('앱 primary는 iOS 기본 파란색 (Material 3 기본 보라가 아님)', () {
    expect(appTheme.colorScheme.primary.toARGB32(), 0xFF007AFF);
  });

  testWidgets('Cupertino 위젯(iOS 다이얼로그 버튼)도 같은 파란색을 쓴다', (tester) async {
    late Color cupertinoPrimary;
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      home: Builder(builder: (context) {
        cupertinoPrimary = CupertinoTheme.of(context).primaryColor;
        return const SizedBox();
      }),
    ));
    expect(cupertinoPrimary.toARGB32(), 0xFF007AFF);
  });
}
