import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/skins/christmas/christmas_dial_background.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

Future<void> _pump(WidgetTester tester, {double angle = 1.5}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Center(child: ChristmasDialBackground(dialSize: 300, angle: angle)),
    ),
  );
}

List<String> _assetNames(WidgetTester tester, Finder finder) => tester
    .widgetList<Image>(finder)
    .map((i) => (i.image as AssetImage).assetName)
    .toList();

const _zeroStripe = 'assets/img/christmas/stripe_zero.png';
const _ring = 'assets/img/christmas/ring.png';

void main() {
  group('ChristmasDialBackground', () {
    testWidgets('angle이 줄무늬 ArcSectorClipper로 전달된다', (tester) async {
      await _pump(tester);
      final clip = tester.widget<ClipPath>(find.byType(ClipPath));
      expect((clip.clipper! as ArcSectorClipper).angle, 1.5);
    });

    testWidgets('링 → 줄무늬 → 0분 줄무늬 → 가운데 순서로 쌓인다', (tester) async {
      await _pump(tester);
      expect(_assetNames(tester, find.byType(Image)), [
        'assets/img/christmas/ring.png',
        'assets/img/christmas/stripes.png',
        _zeroStripe,
        'assets/img/christmas/center.png',
      ]);
    });

    testWidgets('각도로 자르는 건 줄무늬뿐, 0분 줄무늬는 통째로', (tester) async {
      await _pump(tester);
      expect(
        _assetNames(tester, find.descendant(of: find.byType(ClipPath), matching: find.byType(Image))),
        ['assets/img/christmas/stripes.png'],
      );
    });

    testWidgets('남은 시간 0이면 0분 줄무늬 숨김 (별 팔 사이로 삐져나오지 않게)', (tester) async {
      await _pump(tester, angle: 0);
      expect(_assetNames(tester, find.byType(Image)), isNot(contains(_zeroStripe)));
    });

    testWidgets('25분 타이머를 끝까지 돌린 각도 잔차에서도 0분 줄무늬 숨김', (tester) async {
      // DataProvider는 매초 angle -= pi / 1800 을 누적해 종료 시 0이 아닌 잔차가 남는다.
      var angle = 25 * (2 * pi / 60);
      for (var i = 0; i < 25 * 60; i++) {
        angle -= pi / 1800;
      }
      expect(angle, isNot(0)); // 잔차가 실제로 남는 경우인지 확인
      await _pump(tester, angle: angle);
      expect(_assetNames(tester, find.byType(Image)), isNot(contains(_zeroStripe)));
    });

    testWidgets('1초 남으면 0분 줄무늬 표시', (tester) async {
      await _pump(tester, angle: pi / 1800);
      expect(_assetNames(tester, find.byType(Image)), contains(_zeroStripe));
    });

    testWidgets('링을 뺀 레이어 폭 = dialSize', (tester) async {
      await _pump(tester);
      for (final i in tester.widgetList<Image>(find.byType(Image))) {
        if ((i.image as AssetImage).assetName == _ring) continue;
        expect(i.width, 300);
      }
    });

    testWidgets('링은 외곽선이 잘리지 않게 900/880 캔버스 크기 그대로 그려진다', (tester) async {
      await _pump(tester);
      final ring = find.image(const AssetImage(_ring));
      expect(tester.getSize(ring).width, closeTo(300 * 900 / 880, 0.001));
      // 다이얼 영역 밖으로 나온 링 외곽선을 잘라내지 않는다.
      final stack = tester.widget<Stack>(
          find.descendant(of: find.byType(ChristmasDialBackground), matching: find.byType(Stack)).first);
      expect(stack.clipBehavior, Clip.none);
    });

    testWidgets('링은 다른 레이어와 중심이 같다', (tester) async {
      await _pump(tester);
      expect(tester.getCenter(find.image(const AssetImage(_ring))),
          tester.getCenter(find.image(const AssetImage('assets/img/christmas/stripes.png'))));
    });
  });
}
