import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/widgets/permission_guide_logic.dart';

final _hangul = RegExp(r'[가-힣]');

void main() {
  group('permissionGuideKind', () {
    test('둘 다 허용이면 안내 없음', () {
      expect(permissionGuideKind(notificationGranted: true, alarmKitDenied: false), isNull);
    });

    test('알림만 꺼짐', () {
      expect(permissionGuideKind(notificationGranted: false, alarmKitDenied: false),
          PermissionGuideKind.notification);
    });

    test('AlarmKit만 거부', () {
      expect(permissionGuideKind(notificationGranted: true, alarmKitDenied: true),
          PermissionGuideKind.alarmKit);
    });

    test('둘 다 꺼짐', () {
      expect(permissionGuideKind(notificationGranted: false, alarmKitDenied: true),
          PermissionGuideKind.both);
    });
  });

  group('permissionGuideText', () {
    test('기기 언어가 한국어면 모든 경우 한국어', () {
      for (final kind in PermissionGuideKind.values) {
        final t = permissionGuideText(kind, 'ko');
        expect(t.title, contains(_hangul));
        expect(t.body, contains(_hangul));
        expect(t.openSettings, '설정 열기');
        expect(t.close, '닫기');
      }
    });

    test('한국어가 아니면 영어 (일본어 기기 포함)', () {
      for (final lang in ['en', 'ja', 'zh']) {
        for (final kind in PermissionGuideKind.values) {
          final t = permissionGuideText(kind, lang);
          expect(t.title, isNot(contains(_hangul)));
          expect(t.body, isNot(contains(_hangul)));
          expect(t.openSettings, 'Open Settings');
          expect(t.close, 'Close');
        }
      }
    });

    test('경우마다 제목이 다르다', () {
      for (final lang in ['ko', 'en']) {
        final titles = PermissionGuideKind.values.map((k) => permissionGuideText(k, lang).title).toSet();
        expect(titles.length, PermissionGuideKind.values.length);
      }
    });

    test('설정 앱의 항목 이름(알림, 알람)을 경우에 맞게 안내한다', () {
      expect(permissionGuideText(PermissionGuideKind.notification, 'ko').body, contains("'알림'"));
      expect(permissionGuideText(PermissionGuideKind.notification, 'ko').body, isNot(contains("'알람'")));
      expect(permissionGuideText(PermissionGuideKind.alarmKit, 'ko').body, contains("'알람'"));
      expect(permissionGuideText(PermissionGuideKind.both, 'ko').body,
          allOf(contains("'알림'"), contains("'알람'")));
      for (final kind in PermissionGuideKind.values) {
        expect(permissionGuideText(kind, 'ko').body, isNot(contains('알람 및 타이머')));
      }

      expect(permissionGuideText(PermissionGuideKind.notification, 'en').body, contains('Notifications'));
      expect(permissionGuideText(PermissionGuideKind.notification, 'en').body, isNot(contains('Alarms')));
      expect(permissionGuideText(PermissionGuideKind.alarmKit, 'en').body, contains('Alarms'));
      expect(permissionGuideText(PermissionGuideKind.both, 'en').body,
          allOf(contains('Notifications'), contains('Alarms')));
      for (final kind in PermissionGuideKind.values) {
        expect(permissionGuideText(kind, 'en').body, isNot(contains('Timers')));
      }
    });

    test('AlarmKit 안내는 잠금 상태에서도 알람이 울린다는 점을 알린다', () {
      expect(permissionGuideText(PermissionGuideKind.alarmKit, 'ko').body, contains('잠겨 있어도'));
      expect(permissionGuideText(PermissionGuideKind.alarmKit, 'en').body, contains('locked'));
    });
  });
}
