# LivePix — Flutter Android Starter

## What is included
- Arabic RTL-friendly dark interface.
- Pick a still image and a short video from the device gallery.
- Create a local bundle containing the original image, video, and `livepix.json` manifest.
- Browse saved bundle folders from inside the app.

## Important limitation
This starter does **not** yet create an Apple-compatible Live Photo. It creates a paired image/video bundle with a shared ID in its manifest. Apple Live Photo compatibility requires the appropriate image/video metadata and validation on supported Apple software.

## Build
1. Open this folder in a Flutter-capable IDE.
2. Run `flutter pub get`.
3. Run `flutter build apk --release`.

Recommended toolchain for Flutter 3.47.2:
- Android Gradle Plugin: 8.11.1
- Gradle wrapper: 8.14.3
- Java: 17

If the IDE generates Android wrapper files automatically, keep the versions above.
