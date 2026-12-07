import 'dart:math';

import 'package:flutter/material.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

/// 카운트다운이 각도를 매초 누적 감산해 종료 시 0이 아닌 잔차(~1e-13)가 남으므로,
/// 0.5초 분량 미만은 0분으로 본다.
const double _zeroStripeMinAngle = pi / 3600;

/// 링 외곽선은 880 캔버스(=dialSize)를 몇 px 넘어서, 링만 같은 중심의 900 캔버스로 추출했다.
const double _ringCanvasScale = 900 / 880;

/// 빨간 링 위에 흰 줄무늬(남은 시간 구간만)와 가운데 공룡을 겹치는 위젯.
/// 모든 레이어는 같은 캔버스·같은 중심으로 추출되어 겹치기만 하면 정렬된다.
class ChristmasDialBackground extends StatelessWidget {
  final double dialSize;
  final double angle;

  const ChristmasDialBackground({
    super.key,
    required this.dialSize,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: dialSize,
      height: dialSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          OverflowBox(
            maxWidth: dialSize * _ringCanvasScale,
            maxHeight: dialSize * _ringCanvasScale,
            child: Image.asset('assets/img/christmas/ring.png', width: dialSize * _ringCanvasScale),
          ),
          ClipPath(
            clipper: ArcSectorClipper(angle: angle),
            child: Image.asset('assets/img/christmas/stripes.png', width: dialSize),
          ),
          // 12시 선에 걸친 줄무늬는 각도로 자르면 반쪽이 되므로 통째로 그린다.
          // 0분이면 별(foot) 팔 사이로 삐져나와 숨긴다.
          if (angle >= _zeroStripeMinAngle) Image.asset('assets/img/christmas/stripe_zero.png', width: dialSize),
          // 공룡 꼬리가 안쪽 테두리 위로 걸쳐야 해서 링과 같은 레이어에 둔다.
          Image.asset('assets/img/christmas/center.png', width: dialSize),
        ],
      ),
    );
  }
}
