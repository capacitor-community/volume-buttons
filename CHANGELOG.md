# Changelog

All notable changes to this project will be documented in this file.

## v9.0.0

- Support Capacitor 9 on Android API 26+ and iOS 16+.
- Attach the iOS volume view to the Capacitor window and reattach it when its scene becomes active.
- Update the example app to exercise Android R8 and iOS CocoaPods builds with Capacitor 9.

## [v8.0.1](https://github.com/capacitor-community/volume-buttons/compare/v8.0.0...v8.0.1) (2026-07-24)

### Bugfix

- [iOS] prevent crashes by ensuring UIKit operations triggered by volume-button events run on the main thread ([#30](https://github.com/capacitor-community/volume-buttons/pull/30))

## [v8.0.0](https://github.com/capacitor-community/volume-buttons/compare/v7.0.0...v8.0.0) (2026-01-28)

### Chores

- support capacitor v8.0.0 ([#22](https://github.com/capacitor-community/volume-buttons/pull/22)), ([95125fb](https://github.com/capacitor-community/volume-buttons/commit/95125fbd15f879cfa2e187b7828c119a729918c9))
- chore: Update plugin and example app dependencies

## [v7.0.0](https://github.com/capacitor-community/volume-buttons/compare/v6.0.0...v7.0.0) (2025-01-28)

### Chores

- support capacitor v7.0.0 ([#15](https://github.com/capacitor-community/volume-buttons/pull/15)), ([8e88c23](https://github.com/capacitor-community/volume-buttons/commit/8e88c23f109c507e1c13b4de6198c3c37108f368))
- added **Volume Buttons Demo** example application to demo the volume buttons plugin usage

## [v6.0.1](https://github.com/capacitor-community/file-opener/compare/v6.0.0...v6.0.1) (2024-07-23)

### Bugfix

- [Android] suppressVolumeIndicator consumes all key press events, not just volume keys ([#13](https://github.com/capacitor-community/volume-buttons/pull/13)), ([3bb1baf](https://github.com/capacitor-community/volume-buttons/commit/3bb1baf922a25bc5a72882c9eafa4eb717718a2e)), closes [#12](https://github.com/capacitor-community/volume-buttons/issues/12)

## [v6.0.0](https://github.com/capacitor-community/file-opener/compare/v1.0.2...v6.0.0) (2024-04-23)

### Chores

- enable capacitor v6.0.0 support ([#10](https://github.com/capacitor-community/volume-buttons/pull/10)), ([3ef0710](https://github.com/capacitor-community/volume-buttons/commit/3ef0710825a74ec81ed6692d7a27c6927d8f2deb)), closes [#8](https://github.com/capacitor-community/volume-buttons/issues/8)

## [v1.0.2](https://github.com/capacitor-community/file-opener/compare/v1.0.1...v1.0.2) (2024-04-09)

### Features

- [FEATURE] Prevent default buttons behaviour in Android ([#4](https://github.com/capacitor-community/file-opener/pull/4)), ([70e91a5](https://github.com/capacitor-community/volume-buttons/commit/70e91a5ec8de65f7e2d72d8c58d1e525467dbdfd)), closes [#3](https://github.com/capacitor-community/file-opener/issues/3)

## [v1.0.1](https://github.com/capacitor-community/file-opener/compare/v1.0.0...v1.0.1) (2024-01-22)

### Features

- [FEATURE] add method to check if the hardware volume buttons is being watched ([#2](https://github.com/capacitor-community/file-opener/pull/2)), ([88a74e0](https://github.com/capacitor-community/volume-buttons/commit/88a74e0c98e32eb686763439f977a26567891c99)), closes [#1](https://github.com/capacitor-community/file-opener/issues/1)

## v1.0.0

- initial release
