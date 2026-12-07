# 크리스마스 스킨 설계

## 의도

- 디자이너 원본 에셋(`JOGUMAN_뽀모도로_크리스마스-fin.ai`)으로 크리스마스 스킨을 추가한다
- 상시 노출. 원격 on/off·기간 한정 없음 (프로젝트에 Firebase가 없어 사용자가 상시로 결정)

## 목표

- 세로·가로 모두 원본과 같은 모습
- 빨간 링의 흰 줄무늬는 남은 시간 구간(12시부터 시계 방향으로 현재 각도까지)에만 표시. 지난 구간은 빨강만, 0분이면 전체 빨강
- 분침 끝(foot)은 별. 회전해도 똑바로 선다 (원본 45분·60분 아트보드 모두 똑바름)
- 애니메이션 없음. 가운데는 산타모자 공룡 정지 이미지
- 12시(0분) 위치 줄무늬는 각도로 자르지 않고 통째로, 남은 시간 > 0일 때만 표시(카운트다운 각도 잔차 때문에 0.5초 분량 미만은 0으로 봄). 12시 선에 걸쳐 있어 0분일 때 별(foot) 팔 사이로 삐져나오므로 숨김 (사용자 결정, 처음엔 제외했다가 가로 원본에 있어 되살림)

## 비목표

- Firebase/원격 플래그, 시즌 자동 노출
- 버튼·숫자 새 에셋 (원본이 공용 `play/stop/change.png`, 숫자 이미지와 동일)
- 에셋 추출 스크립트를 레포에 포함 (PNG만 커밋)
- 버전 업·릴리즈 노트

## 제약

- 레지스트리 맨 끝에 추가 → 기존 사용자의 Hive `themeIndex` 유지
- 에셋 밀도: 원본 1pt = 1px (440pt 폭 기준 @3x, 기존 에셋과 동일 수준)
- 가로 배치는 `sharedLandscapeAnchors` 그대로. 원본 가로 아트보드 위치(다이얼 x≈0.39, 타이머 x≈0.81, 버튼 y≈0.70)가 이미 일치

## 접근 (세로 배경)

- A. 배경 한 장 `BoxFit.cover` (선택). 19.5:9~20:9 기기에서 원본과 거의 동일. 16:9(SE)는 하늘·덤불이 약 70px씩 잘림. 시뮬레이터 확인 결과 390x844(iPhone 13~16e급)와 SE에서 강아지 뒷다리가 테마 변경 버튼에 가림 (Pro Max는 비켜감) → 원본 에셋 존중을 위해 그대로 둠 (사용자 결정)
- B. 조각 배치(하늘 위, 덤불 아래, 선물상자·강아지는 다이얼 기준). 모든 비율에서 간격 유지되지만 이미지 4장 분할 + 세로 전용 장식 배치 hook 신설 필요. SE에서 강아지-버튼 겹침은 B로도 남음
- school식 위·아래 두 장: 선물상자·강아지가 위·아래 조각에 붙어 움직여 다이얼과 간격이 틀어지므로 제외
- 선택 이유: 차이는 SE 가장자리 장식 정도이고 B로도 SE 겹침이 해결되지 않음

## 에셋 (`assets/img/christmas/`, .ai에서 추출 완료)

- `chrono.png` 1180² - 5분 눈금+숫자. 공용 chrono와 같은 크기·배치, 다이얼 중심 기준
- `ring.png` 880² - 빨강+검정 테두리, 줄무늬 없음
- `stripes.png` 880² - 흰 줄무늬 11개(12시 것 제외). 링 면으로 클리핑, 테두리 영역은 비움 (링 위에 얹어도 테두리 보존)
- `stripe_zero.png` 880² - 12시(0분) 줄무늬 1개, 같은 방식으로 마스킹
- `center.png` 880² - 흰 원판, 공룡·모자·눈 자국(원판으로 클리핑), 안쪽 테두리, 테두리 위로 걸친 꼬리
- `star.png` 156² - 별
- `background.png` 1320×2868, `background_landscape.png` 2868×1320 - button/phone 레이어 제외
- ring/stripes/center는 같은 캔버스·같은 중심이라 겹치기만 하면 정렬됨

## 구현

- `lib/skins/christmas/christmas_skin.dart` - `christmasSkinConfig`
  - 다이얼: `dialImageAsset` = christmas chrono, `dialImageScale` = 1180/880 × 0.75 ≈ 1.0057, offset 0
  - `dialBackgroundBuilder` → `ChristmasDialBackground(dialSize, angle)`
  - `timerPainterBuilder` → `EmptyPainter()`, `dialCircleColor`·`dialShadowColor` 투명
  - foot: `star.png`, `clockHandFootWidth` = 156/880 × 0.75 ≈ 0.133, `clockHandFootOffset` = 0.375 - 408/880 × 0.75 ≈ 0.0272, `clockHandFootRotatesWithDial: false`
  - 가운데: `motionWidgetBuilder` → `SizedBox()`, center 배경·그림자 투명, `Clip.none` (공룡은 dialBackground에 포함)
  - `backgroundBuilder` → `background.png` cover (SafeArea 밖 전체 화면, 상태바 뒤까지)
  - `landscapeBackgroundBuilder` → `background_landscape.png` cover
  - `backgroundColor` 흰색, `numberTintColor` null, 버튼 에셋 null(공용)
  - `precacheImagePaths` = 위 에셋 8개
- `lib/skins/christmas/christmas_dial_background.dart` - Stack: `ring.png` → `ClipPath(ArcSectorClipper(angle), stripes.png)` → (`angle >= pi / 3600`, 즉 0.5초 분량 이상일 때) `stripe_zero.png` → `center.png`, 모두 폭 `dialSize`
- `ArcSectorClipper`·`EmptyPainter`는 `school_lane_painter.dart`에서 import (이동하지 않음)
- `ArcSectorClipper` 수정: 각도가 정확히 2π(60분)면 arcTo 시작·끝점이 같아 빈 경로가 되어 줄무늬가 전부 사라짐 → 2π 이상이면 전체 영역 반환. school의 60분 노란 점선 소실도 같이 해결 (계획 수립 중 발견)
- `skin_registry.dart` 맨 끝 등록, `pubspec.yaml` assets에 `assets/img/christmas/` 추가
- CLAUDE.md의 스킨 목록 문구에 christmas 추가

## 테스트·검증

- `test/models/skin_config_test.dart` 스킨 개수 3 → 4
- `test/skins/christmas/christmas_skin_test.dart` - 설정값 회귀(id, foot 에셋·비회전, chrono, 배경 builder 존재, precache 8개)
- `ChristmasDialBackground` 위젯 테스트 - angle이 `ArcSectorClipper`로 전달, 각도로 자르는 건 stripes뿐, angle 0이면 stripe_zero 숨김
- 에셋 존재 검사는 기존 `asset_paths_test.dart`가 자동 커버
- `flutter analyze`, `flutter test`
- 시뮬레이터: iPhone Pro Max·iPhone 16·iPhone SE 세로, 1기종 가로. 0분·45분·60분 화면을 원본과 비교

## 구현자 재량

- 별 위치·크기 미세 조정 (기기에서 원본과 비교해 오차가 보일 때만)
