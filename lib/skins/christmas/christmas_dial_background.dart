import 'package:flutter/material.dart';
import 'package:joguman_pomodoro/skins/school/school_lane_painter.dart';

/// 빨간 링 위에 흰 줄무늬(남은 시간 구간만)와 가운데 공룡을 겹치는 위젯.
/// 세 이미지는 같은 캔버스·같은 중심으로 추출되어 겹치기만 하면 정렬된다.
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
        children: [
          Image.asset('assets/img/christmas/ring.png', width: dialSize),
          ClipPath(
            clipper: ArcSectorClipper(angle: angle),
            child: Image.asset('assets/img/christmas/stripes.png', width: dialSize),
          ),
          // 12시 선에 걸친 줄무늬는 각도로 자르면 반쪽이 되므로 통째로 그린다.
          // 0분이면 별(foot) 팔 사이로 삐져나와 숨긴다.
          if (angle > 0) Image.asset('assets/img/christmas/stripe_zero.png', width: dialSize),
          // 공룡 꼬리가 안쪽 테두리 위로 걸쳐야 해서 링과 같은 레이어에 둔다.
          Image.asset('assets/img/christmas/center.png', width: dialSize),
        ],
      ),
    );
  }
}
