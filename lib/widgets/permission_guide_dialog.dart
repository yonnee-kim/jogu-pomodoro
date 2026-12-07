import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:joguman_pomodoro/widgets/permission_guide_logic.dart';

/// 꺼진 권한을 경우에 맞게 설명하는 다이얼로그. iOS는 Cupertino, 그 외는 Material 모양.
/// '설정 열기'를 누르면 true, 닫으면 false.
Future<bool> showPermissionGuideDialog(
  BuildContext context, {
  required PermissionGuideKind kind,
  required String languageCode,
}) async {
  final text = permissionGuideText(kind, languageCode);
  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(text.title),
      content: Text(text.body),
      actions: [
        _action(context, text.close, () => Navigator.of(context).pop(false)),
        _action(context, text.openSettings, () => Navigator.of(context).pop(true), isDefault: true),
      ],
    ),
  );
  return result ?? false;
}

/// 앱에 테마가 없어 Material 3 기본 primary(보라)가 버튼에 칠해지므로 iOS 기본 파란색을 직접 지정한다.
Widget _action(BuildContext context, String label, VoidCallback onPressed, {bool isDefault = false}) {
  final blue = CupertinoDynamicColor.resolve(CupertinoColors.systemBlue, context);
  switch (Theme.of(context).platform) {
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      return CupertinoDialogAction(
        isDefaultAction: isDefault,
        textStyle: TextStyle(color: blue),
        onPressed: onPressed,
        child: Text(label),
      );
    default:
      return TextButton(
        style: TextButton.styleFrom(foregroundColor: blue),
        onPressed: onPressed,
        child: Text(label),
      );
  }
}
