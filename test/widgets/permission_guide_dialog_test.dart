import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/widgets/permission_guide_dialog.dart';
import 'package:joguman_pomodoro/widgets/permission_guide_logic.dart';

/// 버튼을 눌러 다이얼로그를 띄우고, 닫힌 뒤의 반환값을 [onResult]로 넘긴다.
Future<void> _pumpOpener(
  WidgetTester tester, {
  required PermissionGuideKind kind,
  required String languageCode,
  required void Function(bool) onResult,
  TargetPlatform? platform,
}) async {
  await tester.pumpWidget(MaterialApp(
    // 앱처럼 테마를 따로 지정하지 않는다 (Material 3 기본 primary = 보라).
    theme: ThemeData(platform: platform),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async =>
            onResult(await showPermissionGuideDialog(context, kind: kind, languageCode: languageCode)),
        child: const Text('open'),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('showPermissionGuideDialog', () {
    testWidgets('경우와 언어에 맞는 제목·본문·버튼을 보여준다', (tester) async {
      await _pumpOpener(tester,
          kind: PermissionGuideKind.alarmKit, languageCode: 'ko', onResult: (_) {});
      final text = permissionGuideText(PermissionGuideKind.alarmKit, 'ko');
      expect(find.text(text.title), findsOneWidget);
      expect(find.text(text.body), findsOneWidget);
      expect(find.text('설정 열기'), findsOneWidget);
      expect(find.text('닫기'), findsOneWidget);
    });

    testWidgets('설정 열기를 누르면 true를 돌려주고 닫힌다', (tester) async {
      bool? result;
      await _pumpOpener(tester,
          kind: PermissionGuideKind.both, languageCode: 'en', onResult: (r) => result = r);
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('Open Settings'), findsNothing);
    });

    testWidgets('닫기를 누르면 false를 돌려주고 닫힌다', (tester) async {
      bool? result;
      await _pumpOpener(tester,
          kind: PermissionGuideKind.notification, languageCode: 'en', onResult: (r) => result = r);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
      expect(find.text('Close'), findsNothing);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('버튼 글자색은 앱 테마(보라)가 아니라 iOS 기본 파란색 (${platform.name})', (tester) async {
        await _pumpOpener(tester,
            kind: PermissionGuideKind.alarmKit, languageCode: 'ko', onResult: (_) {}, platform: platform);
        for (final label in ['설정 열기', '닫기']) {
          final rich = tester.widget<RichText>(find.descendant(of: find.text(label), matching: find.byType(RichText)).first);
          expect(rich.text.style?.color?.toARGB32(), _systemBlueLight, reason: label);
        }
      });
    }
  });
}

/// CupertinoColors.systemBlue의 라이트 모드 값.
const _systemBlueLight = 0xFF007AFF;
