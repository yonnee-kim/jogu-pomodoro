# 출시 빌드. `make ios-release android-aab`처럼 같이 부르면 bump가 한 번만 돌아 두 스토어 빌드 번호가 같다.
# 마케팅 버전(1.0.8 등)은 pubspec.yaml에서 직접 고치고, make는 +N 빌드 번호만 올린다.
# 올린 뒤 pubspec.yaml 번호 변경을 커밋해야 다른 Mac에서 같은 번호를 다시 쓰지 않는다.

ARCHIVE := build/ios/archive/Runner.xcarchive
# Organizer는 이 폴더 아래 .xcarchive를 목록에 보여 준다
ORGANIZER_ARCHIVE := $(HOME)/Library/Developer/Xcode/Archives/$(shell date +%Y-%m-%d)/Runner-$(shell date +%H%M%S).xcarchive

.PHONY: bump ios-release android-key android-aab

# 스토어는 같은 빌드 번호를 다시 받지 않으므로 pubspec.yaml의 +N을 1 올린다
bump:
	@perl -i -pe 's/^(version:\s*[\d.]+\+)(\d+)/$$1.($$2+1)/e' pubspec.yaml
	@grep '^version:' pubspec.yaml

# flutter build ipa는 export가 실패해도 exit 0이라, 업로드는 xcodebuild로 따로 해서 실패를 잡는다
ios-release: bump
	flutter build ipa --release
	mkdir -p "$(dir $(ORGANIZER_ARCHIVE))"
	cp -R $(ARCHIVE) "$(ORGANIZER_ARCHIVE)"
	xcodebuild -exportArchive -allowProvisioningUpdates \
		-archivePath "$(ORGANIZER_ARCHIVE)" \
		-exportOptionsPlist ios/ExportOptions.plist \
		-exportPath build/ios/upload

# 릴리스 서명 키(android/key.properties, 레포 밖 관리)가 없으면 번호를 올리기 전에 멈춘다
android-key:
	@test -f android/key.properties || { echo "android/key.properties 없음: 업로드 키스토어 정보를 넣은 뒤 다시 실행"; exit 1; }

android-aab: android-key bump
	flutter build appbundle --release
	@echo "Play에 올릴 파일: build/app/outputs/bundle/release/app-release.aab"
