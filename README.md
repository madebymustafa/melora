# Melora

Audiobook app built in four client stacks from one shared design system and mock catalog.

## Stack

- SwiftUI for iOS, including CarPlay templates and home screen widgets
- Flutter
- React Native with Expo Router
- Jetpack Compose for Android, including a playback widget

## Layout

```
melora-design/          shared design system, Figma source, and platform sources
melora-flutter/         Flutter delivery
melora-react-native/    Expo delivery
melora-jetpack-compose/ Android delivery
melora-swiftui/         SwiftUI delivery
```

`melora-design/shared` holds the mock catalog JSON, audiobook covers, icons, fonts, images, and audio samples used across platforms. Each platform folder also keeps a synchronized copy under `shared/`.

The Figma source is at `melora-design/figma/melora.fig`; open it in Figma rather than editing the binary file as text. The Xcode project is at `melora-design/swiftui/Audiobook.xcodeproj`.

Run `melora-design/shared/scripts/sync-mock-data.sh` after changing files in `melora-design/shared/mock-data`. The Android Gradle build also syncs shared assets on every build.

## Running

```bash
# Flutter
cd melora-flutter/flutter
flutter pub get
flutter run

# React Native
cd melora-react-native/react-native
npm install
npm start

# Android
cd melora-jetpack-compose/android-compose
./gradlew assembleDebug
```

Open the Xcode project for the SwiftUI build.

Build output and local tool caches are listed in `.gitignore`.
