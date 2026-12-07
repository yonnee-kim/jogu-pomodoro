import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/skins/christmas/christmas_dial_background.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

Future<void> _pump(WidgetTester tester) {
  return tester.pumpWidget(
    const MaterialApp(
      home: Center(child: ChristmasDialBackground(dialSize: 300, angle: 1.5)),
    ),
  );
}

void main() {
  group('ChristmasDialBackground', () {
    testWidgets('angle이 줄무늬 ArcSectorClipper로 전달된다', (tester) async {
      await _pump(tester);
      final clip = tester.widget<ClipPath>(find.byType(ClipPath));
      expect((clip.clipper! as ArcSectorClipper).angle, 1.5);
    });

    testWidgets('링 → 줄무늬 → 가운데 순서로 쌓인다', (tester) async {
      await _pump(tester);
      final names = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => (i.image as AssetImage).assetName)
          .toList();
      expect(names, [
        'assets/img/christmas/ring.png',
        'assets/img/christmas/stripes.png',
        'assets/img/christmas/center.png',
      ]);
      expect(
        find.descendant(of: find.byType(ClipPath), matching: find.byType(Image)),
        findsOneWidget,
      );
    });

    testWidgets('모든 레이어 폭 = dialSize', (tester) async {
      await _pump(tester);
      for (final i in tester.widgetList<Image>(find.byType(Image))) {
        expect(i.width, 300);
      }
    });
  });
}
