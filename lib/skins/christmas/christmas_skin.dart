import 'package:flutter/material.dart';
import 'package:joguman_pomodoro/models/skin_config.dart';
import 'package:joguman_pomodoro/skins/christmas/christmas_dial_background.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

// 비율 근거: 원본에서 링 캔버스 880px = 다이얼 배경 크기(0.75 × clockSize).
final christmasSkinConfig = SkinConfig(
  id: 'christmas',
  backgroundColor: Colors.white,
  dialCircleColor: Colors.transparent,
  dialShadowColor: Colors.transparent,
  // EmptyPainter라 쓰이지 않지만 필수 인자 — 링 빨강
  leftTimeColor: const Color(0xFFE11C2A),
  numberTintColor: null,
  // 별 중심은 다이얼 중심에서 408.06px, 별 캔버스 156px
  clockHandFootOffset: 0.375 - 408.06 / 880 * 0.75,
  clockHandFootAsset: 'assets/img/christmas/star.png',
  clockHandFootWidth: 156 / 880 * 0.75,
  clockHandFootRotatesWithDial: false,
  centerShadowColor: Colors.transparent,
  centerBackgroundColor: Colors.transparent,
  centerShadowBlur: 0,
  centerShadowSpread: 0,
  centerClipBehavior: Clip.none,
  motionWidgetBuilder: () => const SizedBox(),
  backgroundBuilder: () => Image.asset(
    'assets/img/christmas/background.png',
    fit: BoxFit.cover,
  ),
  landscapeBackgroundBuilder: (bool isStarted) => Image.asset(
    'assets/img/christmas/background_landscape.png',
    fit: BoxFit.cover,
  ),
  dialImageAsset: 'assets/img/christmas/chrono.png',
  dialImageOffset: Offset.zero,
  // chrono 캔버스 1180px
  dialImageScale: 1180 / 880 * 0.75,
  timerPainterBuilder: (double angle, Color color) => EmptyPainter(),
  dialBackgroundBuilder: (double dialSize, double angle) =>
      ChristmasDialBackground(dialSize: dialSize, angle: angle),
  precacheImagePaths: [
    'assets/img/christmas/chrono.png',
    'assets/img/christmas/ring.png',
    'assets/img/christmas/stripes.png',
    'assets/img/christmas/stripe_zero.png',
    'assets/img/christmas/center.png',
    'assets/img/christmas/star.png',
    'assets/img/christmas/background.png',
    'assets/img/christmas/background_landscape.png',
  ],
  prefetchGifPaths: [],
);
