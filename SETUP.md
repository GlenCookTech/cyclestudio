# Ride Builder - Setup Guide

## Prerequisites
- Flutter SDK 3.2+
- A Supabase project
- A Spotify Developer app

## 1. Flutter Setup

```bash
cd ride_builder
flutter pub get
```

## 2. Supabase Setup

1. Create a project at [supabase.com](https://supabase.com)
2. Go to Settings → API and copy your **Project URL** and **anon key**
3. Update `lib/config/supabase_config.dart`:

```dart
static const url = 'https://your-project.supabase.co';
static const anonKey = 'your-anon-key';
```

4. Enable **Email Auth** in Authentication → Providers

## 3. Spotify Setup

1. Create an app at [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard)
2. Add redirect URI: `ridebuilder://callback`
3. Copy your **Client ID**
4. Update `lib/services/spotify_service.dart`:

```dart
static const clientId = 'your-spotify-client-id';
```

## 4. Fonts (Optional)

Download [Space Grotesk](https://fonts.google.com/specimen/Space+Grotesk) and place the `.ttf` files in `assets/fonts/`. Or remove the `fonts` section from `pubspec.yaml` to use the default font.

## 5. Run

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Web
flutter run -d chrome
```

## Deep Link Setup (for Spotify OAuth callback)

### Android
Add to `android/app/src/main/AndroidManifest.xml` inside `<activity>`:

```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="ridebuilder" android:host="callback" />
</intent-filter>
```

### iOS
Add to `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>ridebuilder</string>
    </array>
  </dict>
</array>
```
