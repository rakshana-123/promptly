# Promptly
Discover. Copy. Create. An offline Flutter Android app.

## Run
1. Install Flutter (stable) and Android Studio. In SDK Manager add SDK Platform (API 35+), Build Tools and Emulator.
2. In Device Manager create a Pixel 8 with Android 15.
3. In this folder:

       flutter create --platforms=android --org com.promptly .
       flutter doctor
       flutter pub get
       dart run flutter_launcher_icons
       flutter emulators
       flutter emulators --launch <emulator_id>
       flutter run

`flutter create` adds the android/ folder and AndroidManifest.xml. Set android:label="Promptly" there.
No extra permissions are needed.

## APK
    flutter build apk --release
Output: build/app/outputs/flutter-apk/app-release.apk
This uses the debug signing key. For the Play Store, add your own keystore:
https://docs.flutter.dev/deployment/android

## Structure
lib/domain (entity, repository contract), lib/data (JSON repository),
lib/core (view model, Riverpod providers), lib/features (screens).
gen.py regenerates the dataset and images.
