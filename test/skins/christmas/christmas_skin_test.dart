import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joguman_pomodoro/skins/christmas/christmas_dial_background.dart';
import 'package:joguman_pomodoro/skins/christmas/christmas_skin.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';
import 'package:joguman_pomodoro/skins/skin_registry.dart';

const _dir = 'assets/img/christmas';

String _assetName(Widget w) => ((w as Image).image as AssetImage).assetName;

void main() {
  group('christmasSkinConfig 검증', () {
    final c = christmasSkinConfig;

    test('id는 christmas, 스킨 목록 맨 끝', () {
      expect(c.id, 'christmas');
      expect(skinConfigs.last.id, 'christmas');
    });

    test('foot은 별, 회전해도 똑바로', () {
      expect(c.clockHandFootAsset, '$_dir/star.png');
      expect(c.clockHandFootRotatesWithDial, isFalse);
      expect(c.clockHandFootWidth, closeTo(0.133, 0.001));
      expect(c.clockHandFootOffset, closeTo(0.0272, 0.0001));
    });

    test('다이얼은 크리스마스 chrono, 링 캔버스 비율로 배치', () {
      expect(c.dialImageAsset, '$_dir/chrono.png');
      expect(c.dialImageScale, closeTo(1.0057, 0.0001));
      expect(c.dialImageOffset, Offset.zero);
      expect(c.dialCircleColor, Colors.transparent);
      expect(c.dialShadowColor, Colors.transparent);
    });

    test('기본 남은시간 호 대신 링 줄무늬', () {
      expect(c.timerPainterBuilder!(1.0, Colors.red), isA<EmptyPainter>());
      expect(c.dialBackgroundBuilder!(300, 1.0), isA<ChristmasDialBackground>());
    });

    test('세로 배경은 한 장 cover', () {
      final bg = c.backgroundBuilder!() as Image;
      expect(_assetName(bg), '$_dir/background.png');
      expect(bg.fit, BoxFit.cover);
    });

    test('가로모드는 가로 전용 배경 cover', () {
      final bg = c.landscapeBackgroundBuilder!(false) as Image;
      expect(_assetName(bg), '$_dir/background_landscape.png');
      expect(bg.fit, BoxFit.cover);
    });

    test('버튼·숫자는 공용 에셋', () {
      expect(c.playButtonAsset, isNull);
      expect(c.stopButtonAsset, isNull);
      expect(c.changeButtonAsset, isNull);
      expect(c.numberTintColor, isNull);
    });

    test('에셋 8개 precache, GIF 없음', () {
      expect(c.precacheImagePaths.toSet(), {
        '$_dir/chrono.png',
        '$_dir/ring.png',
        '$_dir/stripes.png',
        '$_dir/stripe_zero.png',
        '$_dir/center.png',
        '$_dir/star.png',
        '$_dir/background.png',
        '$_dir/background_landscape.png',
      });
      expect(c.prefetchGifPaths, isEmpty);
    });
  });
}
