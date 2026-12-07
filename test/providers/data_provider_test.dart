import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/providers/angle_provider.dart';
import 'package:joguman_pomodoro/providers/data_provider.dart';
import 'package:provider/provider.dart';

/// 테스트 환경에는 플러그인 구현체가 없어 cancleTimer()의 알림 취소가 실패하므로 무동작으로 대체한다.
class _NoopNotificationsPlatform extends FlutterLocalNotificationsPlatform {
  @override
  Future<void> cancel(int id) async {}
}

const _permissionChannel = MethodChannel('flutter.baseflow.com/permissions/methods');

Future<BuildContext> _pumpProviders(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AngleProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
      ],
      child: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ),
  );
  return ctx;
}

void main() {
  setUp(() {
    FlutterLocalNotificationsPlatform.instance = _NoopNotificationsPlatform();
    // 알림 권한 거부(0)로 응답해 종료 알림 예약 경로를 건너뛴다.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissionChannel, (call) async => 0);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissionChannel, null);
  });

  group('DataProvider 타이머 종료', () {
    testWidgets('백그라운드에서 끝난 채 복귀해 tick이 타이머를 멈추면 리스너가 멈춘 상태를 받는다', (tester) async {
      final ctx = await _pumpProviders(tester);
      final data = ctx.read<DataProvider>();
      data.setCurrSec(60);
      await data.setMyTimer(ctx);
      expect(data.myTimer!.isActive, isTrue);

      // setTimerByLifecycle은 복귀 시 이미 지난 시간을 음수 밀리초로 반영한다.
      data.setCurrSec(0, milliseconds: -25340);
      bool? activeAtLastNotify;
      bool? startedAtLastNotify;
      data.addListener(() {
        activeAtLastNotify = data.myTimer?.isActive;
        startedAtLastNotify = data.isStarted;
      });

      await tester.pump(const Duration(milliseconds: 150));

      expect(data.myTimer!.isActive, isFalse);
      // 재생/일시정지 버튼은 리스너 알림으로만 다시 그려진다.
      expect(activeAtLastNotify, isFalse);
      expect(startedAtLastNotify, isFalse);
    });
  });
}
