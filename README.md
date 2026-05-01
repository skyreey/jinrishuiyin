# Watermark Camera

A cross-platform watermark camera app supporting Android and HarmonyOS.

## Features

- **Camera**: Take photos with front/back camera support
- **Timestamp Watermark**: Automatic date/time overlay
- **GPS Location Watermark**: Current location with address
- **Weather Watermark**: Real-time weather conditions (requires API key)
- **Custom Templates**: Create and manage multiple watermark templates
- **Gallery**: View, share, and delete captured photos
- **Template Management**: Full CRUD for watermark templates

## Setup

### 1. Weather API (Optional)

To enable weather watermark, get a free API key from [OpenWeatherMap](https://openweathermap.org/api):

1. Sign up at openweathermap.org
2. Copy your API key
3. Edit `lib/core/weather/weather_service.dart`
4. Replace `YOUR_API_KEY` with your actual key:

```dart
static const String _apiKey = 'your_actual_api_key_here';
```

### 2. Android SDK

The app requires Android SDK. If not installed:

1. Download [Android Studio](https://developer.android.com/studio)
2. Install and run Android Studio to set up SDK
3. Set environment variable: `ANDROID_HOME=C:\Users\<you>\AppData\Local\Android\Sdk`

### 3. Run the App

```bash
cd watermark_camera
flutter pub get
flutter run
```

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── models/
│   └── watermark_template.dart   # Data models
├── core/
│   ├── camera/camera_service.dart      # Camera handling
│   ├── watermark/watermark_engine.dart # Image processing
│   ├── location/location_service.dart   # GPS service
│   └── weather/weather_service.dart     # Weather API
├── screens/
│   ├── camera_screen.dart         # Main camera UI
│   ├── settings_screen.dart       # Settings UI
│   ├── gallery_screen.dart        # Photo gallery
│   └── template_manager_screen.dart # Template editor
└── services/
    └── template_service.dart       # Template persistence
```

## Permissions

The app requires these permissions (configured in AndroidManifest.xml):

- `CAMERA` - Taking photos
- `ACCESS_FINE_LOCATION` - GPS coordinates
- `ACCESS_COARSE_LOCATION` - Approximate location
- `INTERNET` - Weather API calls
- `WRITE_EXTERNAL_STORAGE` - Saving photos

## Building APK

```bash
flutter build apk --release
```

APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## Building for HarmonyOS

Flutter supports HarmonyOS natively. To build:

```bash
flutter build apk --release
# or for HarmonyOS specific build:
flutter build app --release
```

## Screenshots

- Camera Screen: Live preview with watermark overlay
- Settings: Toggle elements, adjust style, position
- Gallery: Grid view with share/delete options
- Template Manager: Create and manage custom templates
