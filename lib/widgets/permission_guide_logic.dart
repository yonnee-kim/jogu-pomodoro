/// 우측 상단 권한 안내 버튼·다이얼로그의 경우 판정과 문구 (순수 함수).
/// 문구는 앱 번역(easy_localization)과 별개로 기기 언어가 한국어면 한국어, 그 외는 영어다.
library;

enum PermissionGuideKind { notification, alarmKit, both }

class PermissionGuideText {
  final String title;
  final String body;
  final String openSettings;
  final String close;

  const PermissionGuideText({
    required this.title,
    required this.body,
    required this.openSettings,
    required this.close,
  });
}

/// 안내가 필요한 경우. 둘 다 허용이면 null.
/// AlarmKit은 거부일 때만 안내한다 (미결정이면 첫 타이머 시작 때 시스템이 묻는다).
PermissionGuideKind? permissionGuideKind({
  required bool notificationGranted,
  required bool alarmKitDenied,
}) {
  if (!notificationGranted && alarmKitDenied) return PermissionGuideKind.both;
  if (!notificationGranted) return PermissionGuideKind.notification;
  if (alarmKitDenied) return PermissionGuideKind.alarmKit;
  return null;
}

PermissionGuideText permissionGuideText(PermissionGuideKind kind, String languageCode) {
  final ko = languageCode == 'ko';
  switch (kind) {
    case PermissionGuideKind.notification:
      return ko
          ? const PermissionGuideText(
              title: '알림이 꺼져 있어요',
              body: "알림을 허용하지 않으면 타이머가 끝나도 알려드릴 수 없어요.\n설정에서 '알림'을 켜 주세요.",
              openSettings: '설정 열기',
              close: '닫기',
            )
          : const PermissionGuideText(
              title: 'Notifications are off',
              body: "Without notifications, we can't let you know when your timer ends.\n"
                  'Turn on Notifications in Settings.',
              openSettings: 'Open Settings',
              close: 'Close',
            );
    case PermissionGuideKind.alarmKit:
      return ko
          ? const PermissionGuideText(
              title: '알람이 꺼져 있어요',
              body: "'알람 및 타이머'를 허용하면 무음·집중 모드에서도 타이머 종료 알람이 울려요.\n"
                  "지금은 일반 알림으로만 알려드려요. 설정에서 '알람 및 타이머'를 켜 주세요.",
              openSettings: '설정 열기',
              close: '닫기',
            )
          : const PermissionGuideText(
              title: 'Alarms are off',
              body: 'Allow Alarms & Timers so the timer alarm rings even in Silent mode or a Focus.\n'
                  "For now you'll only get a regular notification. Turn on Alarms & Timers in Settings.",
              openSettings: 'Open Settings',
              close: 'Close',
            );
    case PermissionGuideKind.both:
      return ko
          ? const PermissionGuideText(
              title: '알림과 알람이 꺼져 있어요',
              body: "지금은 타이머가 끝나도 알려드릴 수 없어요.\n설정에서 '알림'과 '알람 및 타이머'를 켜 주세요.",
              openSettings: '설정 열기',
              close: '닫기',
            )
          : const PermissionGuideText(
              title: 'Notifications and alarms are off',
              body: "We can't let you know when your timer ends.\n"
                  'Turn on Notifications and Alarms & Timers in Settings.',
              openSettings: 'Open Settings',
              close: 'Close',
            );
  }
}
