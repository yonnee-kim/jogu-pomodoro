import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

void main() {
  group('ArcSectorClipper - 남은 시간 구간', () {
    const size = Size(100, 100);

    test('각도 0이면 빈 영역', () {
      expect(ArcSectorClipper(angle: 0).getClip(size).getBounds().isEmpty, isTrue);
    });

    test('π/2면 12시~3시 사분면만', () {
      final p = ArcSectorClipper(angle: pi / 2).getClip(size);
      expect(p.contains(const Offset(75, 25)), isTrue);
      expect(p.contains(const Offset(25, 25)), isFalse);
      expect(p.contains(const Offset(25, 75)), isFalse);
    });

    test('2π(60분)면 원 전체', () {
      final p = ArcSectorClipper(angle: 2 * pi).getClip(size);
      expect(p.contains(const Offset(25, 50)), isTrue); // 9시
      expect(p.contains(const Offset(40, 10)), isTrue); // 11시
      expect(p.contains(const Offset(75, 50)), isTrue); // 3시
    });

    test('2π 직전이면 9시 포함', () {
      final p = ArcSectorClipper(angle: 2 * pi - 0.01).getClip(size);
      expect(p.contains(const Offset(25, 50)), isTrue);
    });
  });
}
