# LivePix

Flutter Android app for creating a local paired-photo-and-video memory.

## Current features
- Pick a photo and a video from the device gallery.
- Preview the photo and play/seek the selected video.
- Give the memory a title.
- Save a persistent local copy of both files in the app's private documents directory.
- Browse saved memories, share both files, or delete a saved memory.
- No account or subscription is required.

## Important format note
This version stores a photo and a video as two linked files with a local JSON index.
It does **not** yet create the native Apple Live Photo container/metadata. Compatibility
with Apple's Photos app is therefore not claimed.

## Build
Use Flutter 3.47.2 with Java 17, then run `flutter pub get` and build the Android APK.
