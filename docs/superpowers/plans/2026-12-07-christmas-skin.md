# 크리스마스 스킨 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 원본 .ai에서 추출한 에셋으로 상시 노출 크리스마스 스킨을 추가한다 (빨간 링의 흰 줄무늬는 남은 시간 구간에만).

**Architecture:** 기존 선언형 `SkinConfig`에 christmas 설정을 하나 추가한다. 다이얼은 school과 같은 구조로, `dialBackgroundBuilder`에서 링 → (`ArcSectorClipper`로 자른) 줄무늬 → 가운데 공룡을 겹친다. 세로 배경은 한 장 `BoxFit.cover`, 가로는 공용 앵커 + 가로 배경 한 장.

**Tech Stack:** Flutter 3.50 / Dart, provider, hive, flutter_test

**Spec:** `docs/superpowers/specs/2026-12-07-christmas-skin-design.md`

## Global Constraints

- 커밋은 이 작업에서 만든/바꾼 파일만 경로 지정으로 add. `git add -A`, `git add .` 금지
- `analysis_options.yaml`, `pubspec.lock`, `macos/Flutter/GeneratedPluginRegistrant.swift`는 작업 전부터 로컬 변경이 있던 파일. add 금지
- 커밋 메시지: 한국어 `feat:`/`fix:`/`test:`/`docs:` 형식, 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
- 에셋 경로 접두사: `assets/img/christmas/`
- 에셋 원본 위치(추출 완료): `/private/tmp/claude-501/s/461122015396/scratchpad/xmas_out2/` 의 `chrono.png ring.png stripes.png center.png star.png background.png background_landscape.png`
- 레지스트리 맨 끝에 추가 (기존 Hive `themeIndex` 유지)
- 버튼·숫자는 공용 에셋 (버튼 에셋 필드 null, `numberTintColor` null)

## Review Focus

- 60:00(각도 정확히 2π, 시작 전) → 링 전체에 줄무늬. 현재 `ArcSectorClipper`는 2π에서 빈 경로를 돌려줘 줄무늬가 전부 사라진다 (Task 1에서 수정·고정)
- 0:00(각도 0) → 줄무늬 없음, 링 전체 빨강 (Task 1 테스트)
- 줄무늬는 12시에서 시작해 시계 방향, 다이얼 중심 기준 (Task 1 π/2 테스트)
- christmas를 고른 사용자가 앱을 재시작 → apple로 초기화되지 않고 christmas 복원 (Task 3 테스트)
- 가로모드 → 세로 배경을 늘린 게 아니라 가로 전용 배경 (Task 3 테스트)

---

### Task 1: ArcSectorClipper 2π(60분) 전체 원 수정

`ArcSectorClipper`는 school과 공유한다. 이 수정으로 school도 60분일 때 노란 점선이 사라지던 문제가 같이 고쳐진다.

**Files:**
- Modify: `lib/skins/school/school_lane_painter.dart` (`ArcSectorClipper.getClip`)
- Test: `test/skins/school/school_lane_painter_test.dart` (신규)

**Interfaces:**
- Produces: `ArcSectorClipper({required double angle})` - `angle >= 2π`이면 전체 영역, `angle <= 0`이면 빈 경로. 시그니처 변경 없음

- [ ] **Step 1: 설계·계획 문서 커밋**

```bash
git add docs/superpowers/specs/2026-12-07-christmas-skin-design.md docs/superpowers/plans/2026-12-07-christmas-skin.md
git commit -m "docs: 크리스마스 스킨 설계·구현 계획"
```

- [ ] **Step 2: 실패하는 테스트 작성**

```dart
// test/skins/school/school_lane_painter_test.dart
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
```

- [ ] **Step 3: 실패 확인**

Run: `flutter test test/skins/school/school_lane_painter_test.dart`
Expected: `2π(60분)면 원 전체`만 FAIL (나머지 PASS)

- [ ] **Step 4: 수정**

`getClip` 맨 앞(빈 경로 분기 옆)에 `angle >= 2 * pi`이면 `Path()..addRect(Offset.zero & size)` 반환. 이유 주석 한 줄: 시작점과 끝점이 같으면 arcTo가 빈 경로가 됨.

- [ ] **Step 5: 통과 확인**

Run: `flutter test test/skins/school/school_lane_painter_test.dart`
Expected: All tests passed

- [ ] **Step 6: 커밋**

```bash
git add lib/skins/school/school_lane_painter.dart test/skins/school/school_lane_painter_test.dart
git commit -m "fix: 60분(2π)일 때 남은 시간 구간 클리핑이 사라지던 문제 수정"
```

---

### Task 2: 크리스마스 에셋 + 다이얼 배경 위젯

**Files:**
- Create: `assets/img/christmas/` 에 에셋 7개 (Global Constraints의 원본 위치에서 복사, 파일명 그대로)
- Modify: `pubspec.yaml` assets에 `- assets/img/christmas/` (`- assets/img/school/` 다음 줄)
- Create: `lib/skins/christmas/christmas_dial_background.dart`
- Test: `test/skins/christmas/christmas_dial_background_test.dart`

**Interfaces:**
- Consumes: `ArcSectorClipper` (Task 1, `package:joguman_pomodoro/skins/school/school_lane_painter.dart`)
- Produces: `class ChristmasDialBackground extends StatelessWidget` - `const ChristmasDialBackground({super.key, required double dialSize, required double angle})`. 크기 `dialSize` 정사각형, Stack(center): `ring.png` → `ClipPath(clipper: ArcSectorClipper(angle: angle), child: stripes.png)` → `center.png`, 모든 Image 폭 `dialSize`

- [ ] **Step 1: 에셋 복사 + pubspec 등록**

Run: `mkdir -p assets/img/christmas && cp /private/tmp/claude-501/s/461122015396/scratchpad/xmas_out2/{chrono,ring,stripes,center,star,background,background_landscape}.png assets/img/christmas/ && ls assets/img/christmas | wc -l`
Expected: `7`

- [ ] **Step 2: 실패하는 테스트 작성**

```dart
// test/skins/christmas/christmas_dial_background_test.dart
// MaterialApp(home: Center(child: ChristmasDialBackground(dialSize: 300, angle: 1.5))) 를 pump
testWidgets('angle이 줄무늬 ArcSectorClipper로 전달된다', ...
  final clip = tester.widget<ClipPath>(find.byType(ClipPath));
  expect((clip.clipper! as ArcSectorClipper).angle, 1.5);
testWidgets('링 → 줄무늬 → 가운데 순서로 쌓인다', ...
  final names = tester.widgetList<Image>(find.byType(Image))
      .map((i) => (i.image as AssetImage).assetName).toList();
  expect(names, ['assets/img/christmas/ring.png', 'assets/img/christmas/stripes.png', 'assets/img/christmas/center.png']);
  expect(find.descendant(of: find.byType(ClipPath), matching: find.byType(Image)), findsOneWidget);
testWidgets('모든 레이어 폭 = dialSize', ...
  for (final i in tester.widgetList<Image>(find.byType(Image))) { expect(i.width, 300); }
```

- [ ] **Step 3: 실패 확인**

Run: `flutter test test/skins/christmas/christmas_dial_background_test.dart`
Expected: FAIL (`christmas_dial_background.dart` 없음)

- [ ] **Step 4: `ChristmasDialBackground` 구현** (Interfaces 그대로, school의 `SchoolDialBackground` 구조 참고. 그림자 없음)

- [ ] **Step 5: 통과 확인**

Run: `flutter test test/skins/christmas/christmas_dial_background_test.dart`
Expected: All tests passed

- [ ] **Step 6: 커밋**

```bash
git add assets/img/christmas pubspec.yaml lib/skins/christmas/christmas_dial_background.dart test/skins/christmas/christmas_dial_background_test.dart
git commit -m "feat: 크리스마스 스킨 에셋과 다이얼 배경(남은 시간 줄무늬) 추가"
```

---

### Task 3: christmasSkinConfig + 레지스트리 등록

**Files:**
- Create: `lib/skins/christmas/christmas_skin.dart`
- Modify: `lib/skins/skin_registry.dart` (import + `skinConfigs` 맨 끝에 `christmasSkinConfig`)
- Modify: `test/models/skin_config_test.dart:8-10` (3 → 4)
- Modify: `test/providers/theme_provider_test.dart` (복원 테스트 추가)
- Modify: `CLAUDE.md` (`skinConfigs` list (currently apple, wash, school) → apple, wash, school, christmas)
- Test: `test/skins/christmas/christmas_skin_test.dart`

**Interfaces:**
- Consumes: `ChristmasDialBackground` (Task 2), `EmptyPainter`·`ArcSectorClipper` (`school_lane_painter.dart`)
- Produces: `final christmasSkinConfig = SkinConfig(...)`, id `'christmas'`

- [ ] **Step 1: 실패하는 테스트 작성**

```dart
// test/skins/christmas/christmas_skin_test.dart  (c = christmasSkinConfig)
expect(c.id, 'christmas');
expect(skinConfigs.last.id, 'christmas');
expect(c.clockHandFootAsset, 'assets/img/christmas/star.png');
expect(c.clockHandFootRotatesWithDial, isFalse);
expect(c.clockHandFootWidth, closeTo(0.133, 0.001));
expect(c.clockHandFootOffset, closeTo(0.0272, 0.0001));
expect(c.dialImageAsset, 'assets/img/christmas/chrono.png');
expect(c.dialImageScale, closeTo(1.0057, 0.0001));
expect(c.dialImageOffset, Offset.zero);
expect(c.dialCircleColor, Colors.transparent);
expect(c.dialShadowColor, Colors.transparent);
expect(c.timerPainterBuilder!(1.0, Colors.red), isA<EmptyPainter>());
expect(c.dialBackgroundBuilder!(300, 1.0), isA<ChristmasDialBackground>());
// backgroundBuilder!() / landscapeBackgroundBuilder!(false) 는 Image:
//   (image as AssetImage).assetName == 'assets/img/christmas/background.png' / 'background_landscape.png', fit == BoxFit.cover
expect(c.playButtonAsset, isNull); expect(c.stopButtonAsset, isNull); expect(c.changeButtonAsset, isNull);
expect(c.numberTintColor, isNull);
expect(c.precacheImagePaths.toSet(), {chrono, ring, stripes, center, star, background, background_landscape 의 전체 경로 7개});
expect(c.prefetchGifPaths, isEmpty);
```

```dart
// test/providers/theme_provider_test.dart 에 추가
test('마지막 스킨(christmas) 인덱스가 저장돼 있으면 재시작 후 복원', () async {
  await Hive.box('themeBox').put('themeIndex', skinConfigs.length - 1);
  expect(ThemeProvider().currentSkin.id, 'christmas');
});
```

`skin_config_test.dart`: `'4개 스킨 존재 (apple, wash, school, christmas)'`, `expect(skinConfigs.length, 4)`.

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/skins/christmas/christmas_skin_test.dart test/models/skin_config_test.dart test/providers/theme_provider_test.dart`
Expected: FAIL (`christmas_skin.dart` 없음)

- [ ] **Step 3: `christmasSkinConfig` 구현 + 레지스트리 등록**

값은 spec "구현" 절 그대로. 비율은 계산식으로 적고 근거 주석 한 줄 (링 캔버스 880px = 다이얼 0.75·clockSize):
- `dialImageScale: 1180 / 880 * 0.75`
- `clockHandFootWidth: 156 / 880 * 0.75`
- `clockHandFootOffset: 0.375 - 408.06 / 880 * 0.75`
- `backgroundColor: Colors.white`, `leftTimeColor: Color(0xFFE11C2A)`(EmptyPainter라 미사용, 필수 인자), center 관련: `centerShadowColor`·`centerBackgroundColor` 투명, `centerShadowBlur: 0`, `centerShadowSpread: 0`, `centerClipBehavior: Clip.none`, `motionWidgetBuilder: () => const SizedBox()`
- `backgroundBuilder: () => Image.asset('.../background.png', fit: BoxFit.cover)`, `landscapeBackgroundBuilder: (_) => Image.asset('.../background_landscape.png', fit: BoxFit.cover)`

CLAUDE.md 스킨 목록 문구 수정.

- [ ] **Step 4: 통과 확인**

Run: `flutter analyze && flutter test`
Expected: `No issues found!` (기존 경고가 있으면 이 작업 파일에서 새로 생긴 것만 0), `All tests passed!`

- [ ] **Step 5: 커밋**

```bash
git add lib/skins/christmas/christmas_skin.dart lib/skins/skin_registry.dart test/skins/christmas/christmas_skin_test.dart test/models/skin_config_test.dart test/providers/theme_provider_test.dart CLAUDE.md
git commit -m "feat: 크리스마스 스킨 등록 (상시 노출, 스킨 목록 맨 끝)"
```

---

### Task 4: 시뮬레이터 확인

다른 세션이 쓰는 중일 수 있으니 이미 Booted인 시뮬레이터는 쓰지 않는다. 사용: `iPhone 18 Pro Max` (A2840771-C566-4A34-867A-185188488026), `iPhone 17` (E9196E79-E678-4572-9461-27E82494AD84), `iPhone SE (3rd generation)` (AE7586E4-EC13-4234-9181-8F48C15C3B68).

**Files:** 커밋 대상 없음 (별 위치 미세 조정이 필요할 때만 `christmas_skin.dart` + 테스트 기대값)

- [ ] **Step 1: 확인용 임시 패치 (커밋 금지)**

`ThemeProvider` 생성자에서 `themeIndex = 3`, 시작 시간을 0/45/60분으로 바꿔 가며 확인할 수 있게 `AngleProvider`·`DataProvider` 초기값을 임시 수정. 각 상태마다 `xcrun simctl io <udid> screenshot <scratchpad>/<기기>_<분>.png`

- [ ] **Step 2: 세 기기 세로 스크린샷 비교**

원본 렌더(`/private/tmp/claude-501/s/461122015396/scratchpad/xmas_ai/page-1.png` 45분, `page-3.png` 60분)와 비교:
- 0분 줄무늬 없음, 45분 9시~12시 빨강만, 60분 전체 줄무늬
- 별이 링 띠 가운데, 똑바로 섬
- 배경이 상태바 뒤까지 채워짐, SE에서 하늘·덤불 잘림과 강아지-버튼 겹침이 spec 예상 범위

- [ ] **Step 3: 가로 1기종 확인**

iPhone 18 Pro Max를 가로로 (Simulator 메뉴 Device > Rotate, 안 되면 사용자에게 요청). 가로 배경 위 다이얼·타이머·버튼 위치를 원본 `page-2.png`와 비교

- [ ] **Step 4: 임시 패치 되돌리기**

Run: `git status --short`
Expected: Global Constraints의 기존 로컬 변경 3개 외에 변경 없음

- [ ] **Step 5: 결과 보고**

스크린샷 경로(절대 경로)와 원본 대비 차이를 사용자에게 보고. 별 조정을 했다면 테스트 기대값까지 바꿔 `flutter test` 통과 후 커밋
