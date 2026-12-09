# 스토어 출시 글 (App Review Notes · 출시 노트)

App Store Connect·Play Console에 넣는 글의 단일 출처이자 제출 이력 문서. 버전별 개발 과정 기록은 `_docs/version-update-note/`에 따로 둔다.

## 작성·유지 원칙

- 심사 메모 제출본은 영어, 항목·문단당 한 줄. ASC 메모 칸은 줄바꿈을 그대로 살려 문장 중간 줄바꿈이 심사관 화면에서 끊긴다.
- 표준 섹션(앱 소개·로그인·Live Activity·권한·capability)은 해당 동작이 바뀔 때만 고친다. 릴리스마다 바꾸는 건 `[WHAT CHANGED IN x.y.z]`와 출시 노트뿐.
- 스토어 노출 글은 5개 언어: en(기본) · ko · ja · zh-Hans · zh-Hant. 앱 번역(`assets/translations/`)과 같다. Play 언어 태그는 en-US · ko-KR · ja-JP · zh-CN · zh-TW.
- 용어: 스킨(zh-Hans 皮肤, zh-Hant 造型), 알림/알람은 iOS 설정 앱 항목명(Notifications/Alarms, 通知/アラーム, 通知/闹钟, 通知/鬧鐘)을 따른다.
- 글자 수 제한: ASC 심사 메모 4,000 · 이 버전의 새로운 기능 4,000 / Play 출시 노트 언어당 500. 블록마다 글자 수를 적어 둔다.
- 출시 노트는 스토어별로 따로 쓴다. iOS 글에는 Google Play·Android를 쓰지 않고(Guideline 2.3.10), Play 글에는 iOS 전용 동작(AlarmKit 알람, iOS 27 수정)을 쓰지 않는다.
- 동작은 추측하지 않고 코드와 커밋으로 확인한다.
- 업로드·제출·심사 결과마다 제출 이력에 한 줄. 내부 메모는 심사관에게 전달하지 않는다.

---

## 현재 제출본 (1.0.8)

### App Store 심사 메모 (2045자)

App Store Connect > iOS 1.0.8 > 앱 심사 정보 > 메모에 붙여넣는다. 「로그인 필요」는 체크하지 않는다.

```
Thank you for reviewing our app.

[ABOUT THIS APP]
JOGUMAN Pomodoro is a Pomodoro timer. Rotate the dial to set a duration of up to 60 minutes, then tap the start button at the bottom. The skin button next to it switches between character skins.

[SIGN-IN]
No account or sign-in is needed. Every feature works right after launch.

[WHAT CHANGED IN 1.0.8]
- New Christmas skin. Tap the skin button at the bottom until the Christmas skin appears (it is the last skin in the list).
- Fixed an issue where the app did not launch on iOS 27. The app now uses the UIScene life cycle.
- If notifications or alarms (AlarmKit) are turned off, a button appears at the top right. Tapping it explains what is off and how to turn it on in Settings. This guide is shown in Korean when the device language is Korean, and in English otherwise.
- Fixed the pause button staying on screen after a timer ended in the background.

[LIVE ACTIVITY]
While a timer is running, the remaining time is shown on the Lock Screen and in the Dynamic Island, and it disappears when the timer is stopped. On iOS 17 and later, the pause and stop buttons on the Live Activity work through App Intents without opening the app. On iOS 16.1 to 16.x it is display-only.
To test: launch the app, rotate the dial to set a duration, tap start, then lock the device.

[PERMISSIONS]
- Notifications: a local notification when the timer ends.
- Alarms (AlarmKit, iOS 26 and later): the first time a timer starts, the app asks for alarm permission (NSAlarmKitUsageDescription). When the countdown reaches zero, a system alarm rings, and stopping it also dismisses the Live Activity. If permission is denied, the app uses the local notification instead.

[CAPABILITIES]
- Push Notifications is enabled only because ActivityKit requires it for Live Activities. The app does not send remote push notifications.
- The App Group shares timer state and assets between the app and the Live Activity widget extension.

Please feel free to contact us if you need any additional information. Thank you.
```

### 표준 섹션 근거

- 앱 소개: 다이얼 0~60분 설정은 `lib/widgets/pomodoro_cast.dart`, 시작·스킨 버튼은 `lib/screens/home_screen.dart` `BottomButtonWidet`.
- 로그인: 계정 기능 없음. 저장 데이터는 Hive 스킨 번호뿐.
- Live Activity: 1.0.7에서 추가(`_docs/version-update-note/1.0.7+20.md`). 버튼은 iOS 17+ AppIntent.
- 권한: AlarmKit은 iOS 26+, 거부 시 로컬 알림 경로(`lib/utility.dart`). 권한 안내 버튼·문구는 `lib/widgets/permission_guide_logic.dart`(기기 언어 ko면 한국어, 그 외 영어).
- capability: Push Notifications는 ActivityKit 요구사항, App Group은 위젯 익스텐션과 상태·에셋 공유.

### 이 버전의 새로운 기능 (App Store, 4,000자)

App Store Connect > iOS 1.0.8 > 언어별 「이 버전의 새로운 기능」.

- en (306)

```
What's new
- New Christmas skin. Tap the skin button to try it.
- If notifications or alarms are off, a button at the top right shows how to turn them on.
- Fixed an issue where the app did not open on iOS 27.
- Bug fixes, including the pause button staying on screen after a timer ended in the background.
```

- ko (188)

```
이번 업데이트
- 크리스마스 스킨이 새로 나왔어요. 스킨 바꾸기 버튼을 눌러 만나 보세요.
- 알림이나 알람이 꺼져 있으면 오른쪽 위 안내 버튼으로 켜는 방법을 알려 드려요.
- iOS 27에서 앱이 실행되지 않던 문제를 고쳤어요.
- 백그라운드에서 타이머가 끝난 뒤 돌아오면 일시정지 버튼이 남아 있던 문제 등 자잘한 버그를 고쳤어요.
```

- ja (173)

```
今回のアップデート
- クリスマススキンが新登場。スキン切り替えボタンで使ってみてください。
- 通知やアラームがオフのときは、右上の案内ボタンでオンにする方法をお知らせします。
- iOS 27でアプリが起動しない問題を修正しました。
- バックグラウンドでタイマーが終了した後に戻ると一時停止ボタンが残る問題など、細かな不具合を修正しました。
```

- zh-Hans (118)

```
本次更新
- 全新圣诞皮肤上线，点击切换皮肤按钮即可使用。
- 通知或闹钟关闭时，右上角的提示按钮会告诉你如何开启。
- 修复了在 iOS 27 上无法打开应用的问题。
- 修复了计时器在后台结束后返回应用时暂停按钮仍然显示等若干问题。
```

- zh-Hant (122)

```
本次更新
- 全新聖誕造型登場，點選更換造型按鈕即可使用。
- 通知或鬧鐘關閉時，右上角的提示按鈕會告訴你如何開啟。
- 修正在 iOS 27 上無法開啟 App 的問題。
- 修正計時器在背景結束後返回 App 時暫停按鈕仍然顯示等多項問題。
```

### 출시 노트 (Google Play, 언어당 500자)

Play Console > 프로덕션 > 새 버전 > 출시 노트에 블록 그대로 붙여넣는다. 글자 수: ko-KR 155, en-US 248, ja-JP 142, zh-CN 91, zh-TW 93.

```
<ko-KR>
이번 업데이트
- 크리스마스 스킨이 새로 나왔어요. 스킨 바꾸기 버튼을 눌러 만나 보세요.
- 알림이 꺼져 있을 때 오른쪽 위 안내 버튼을 누르면 켜는 방법을 알려 드려요.
- 백그라운드에서 타이머가 끝난 뒤 돌아오면 일시정지 버튼이 남아 있던 문제 등 자잘한 버그를 고쳤어요.
</ko-KR>
<en-US>
What's new
- New Christmas skin. Tap the skin button to try it.
- If notifications are off, tap the button at the top right to see how to turn them on.
- Bug fixes, including the pause button staying on screen after a timer ended in the background.
</en-US>
<ja-JP>
今回のアップデート
- クリスマススキンが新登場。スキン切り替えボタンで使ってみてください。
- 通知がオフのときは、右上の案内ボタンを押すとオンにする方法をお知らせします。
- バックグラウンドでタイマーが終了した後に戻ると一時停止ボタンが残る問題など、細かな不具合を修正しました。
</ja-JP>
<zh-CN>
本次更新
- 全新圣诞皮肤上线，点击切换皮肤按钮即可使用。
- 通知关闭时，点击右上角的提示按钮即可查看开启方法。
- 修复了计时器在后台结束后返回应用时暂停按钮仍然显示等若干问题。
</zh-CN>
<zh-TW>
本次更新
- 全新聖誕造型登場，點選更換造型按鈕即可使用。
- 通知關閉時，點選右上角的提示按鈕即可查看開啟方法。
- 修正計時器在背景結束後返回 App 時暫停按鈕仍然顯示等多項問題。
</zh-TW>
```

---

## 버전별 변경 보관

### 1.0.8

비교 기준 `3ee8f0a`(1.0.7+20) → `fd8d9fb`.

- 크리스마스 스킨: 에셋·다이얼 배경(남은 시간 줄무늬) `ba5edd1`, 등록(상시 노출, 목록 맨 끝) `6a14d42`, 12시 줄무늬 표시 `514847c`, 0:00 줄무늬 잔차 `2b175ef`, 링 외곽선·0분 숫자 `9562c70`
- iOS 27 실행 안 되던 문제: UIScene 생명주기 전환 `0a5aef3`
- 권한 안내: 알림·AlarmKit 꺼짐 시 우측 상단 버튼과 설명 다이얼로그 `2eda6e0`, 문구 수정 `e2d29fe`
- 앱 테마 primary iOS 기본 파랑 `025d0cc`
- 버그: 백그라운드에서 끝난 뒤 복귀 시 일시정지 버튼 남음 `350dea0`, 학교 스킨 60분일 때 남은 시간 구간 클리핑 `a13726e`
- 프로젝트 최소 iOS를 Flutter 엔진 기준 15.0에 맞춤 `7188d88`

### 1.0.7 (+20, 2026-08-16)

잠금화면 타이머(Live Activity·Android 진행형 알림), 가로모드, 스킨 로딩 개선. 심사 메모·출시 노트는 `_docs/version-update-note/1.0.7+20.md`.

---

## 제출 이력

- 2026-08-16 · **1.0.7+20 심사 제출(both)** · `_docs/version-update-note/1.0.7+20.md` 담당자 공유 메시지 기준. 태그 없음
- 2026-12-07 · **1.0.8+21 TestFlight 업로드(iOS)** · 14:40 메인 클론 `fd8d9fb`(+ pubspec 1.0.8, Flutter 3.50.1 pub get으로 바뀐 pubspec.lock)에서 `make ios-release`, Xcode 27.2. 아카이브 Info.plist에 UIApplicationSceneManifest·MinimumOSVersion 15.0 확인. 업로드 경고: LiveActivityExtension의 CFBundleVersion `1`·CFBundleShortVersionString `1.0`이 앱(21·1.0.8)과 다름. 같은 날 main에 합친 Android 빌드 도구 업그레이드(`f19a904`)는 iOS 바이너리와 무관
- 2026-12-09 · **1.0.8+21 ASC 저장(iOS, 심사 미제출)** · API(`~/.config/joguman/store-api/asc.py`)로 버전 1.0.8 생성, 이 문서의 새로운 기능 5개 언어·심사 메모 입력, 빌드 21 연결(수출 규정 `usesNonExemptEncryption` false). 출시 방식 AFTER_APPROVAL(1.0.7과 같음), 심사 연락처는 이전 버전 값. 다시 읽어 문서와 일치 확인
- 2026-12-09 · **1.0.8+21 Play 프로덕션 초안 저장(Android, 검토 미전송)** · API(`play.py` impersonate)로 출시 노트 5개 언어 초안 저장, 게시 중인 1.0.7(20)은 그대로. 같은 날 업로드 키스토어를 이 맥으로 옮겨 `flutter build appbundle --release`(iOS와 같은 21 유지, `make android-aab`는 22로 올림)로 AAB 21을 만들고 API로 이 초안에 붙였다(서명 SHA1 `FD:20:2A:…:11:75`). 출시 시작·검토 전송은 사람이. 이 앱은 커밋이 자동 검토 설정이라 API의 `changesNotSentForReview`가 거부된다(초안은 출시 시작 전까지 검토 대상 아님). 프로덕션 1.0.7이 API 35 타겟이라 Play 정책 경고(업데이트 차단)가 떠 있고, 1.0.8은 targetSdk 36(Flutter 3.50.1 기본값)이라 게시하면 해소
- 2026-12-09 · **1.0.8+21 심사 제출(both)** · 사용자가 ASC·Play Console에서 직접 제출. 결과 대기

---

## 내부 메모 (심사관에게 전달 금지)

- **수출 규정**: `ios/Runner/Info.plist`에 `ITSAppUsesNonExemptEncryption`이 없어 빌드마다 ASC가 암호화 질문을 한다(「누락된 규정 준수」). 콘솔에서 답하거나 API로 빌드의 `usesNonExemptEncryption`을 false로 정한다.
- **대체 알림 critical 등급**: AlarmKit을 못 쓸 때의 로컬 알림이 entitlement 없이 `InterruptionLevel.critical`(`lib/utility.dart`)을 쓴다. time-sensitive 전환은 보류 중.
- **권한 안내 언어**: 다이얼로그는 한국어·영어 두 가지라 ja·zh 기기에서는 영어로 보인다(사용자 결정).
- **크리스마스 스킨**: 시즌과 무관하게 상시 노출(Firebase 없음). 시즌 뒤 숨기려면 앱 업데이트가 필요하다.
- **최소 지원**: iOS 15.0. Flutter 3.50 엔진 MinimumOSVersion이 15.0이라 1.0.8에서 프로젝트 설정도 맞췄다(`7188d88`).
- **빌드 환경**: Xcode 27.2로 빌드해야 UIScene 설정이 들어가 iOS 27에서 켜진다. 업로드 전 `/usr/libexec/PlistBuddy -c "Print :UIApplicationSceneManifest" build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/Info.plist`로 확인.
