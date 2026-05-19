# Gemini Private Wrapper

A high-performance, private Flutter wrapper for Google Gemini with enhanced mobile features.

## Features

- **Private Login:** Secure your access with a local credentials system.
- **Full Screen Mode:** Immersive experience without system UI distractions.
- **Screen Wake Lock:** Keeps the screen on while you are interacting with Gemini.
- **Enhanced Permissions:**
  - Camera access for capturing and uploading photos.
  - Microphone access for voice commands.
  - Location access for personalized information.
  - Media/Storage access for attaching files.
- **Optimized WebView:** Fast and reliable browsing with a custom user agent.
- **Floating Controls:** Easy refresh and logout buttons.

## Prerequisites

- Flutter SDK (v3.11.5 or higher)
- Android SDK / Xcode for mobile builds

## Setup and Installation

1.  **Clone the repository:**
    ```bash
    git clone <repository-url>
    cd gemini_chat
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the application:**
    ```bash
    flutter run
    ```

## Permissions Detail

The app requests the following permissions to ensure full functionality:
- `CAMERA`: To capture photos.
- `RECORD_AUDIO`: For voice input.
- `ACCESS_FINE_LOCATION`: For location-based responses.
- `READ/WRITE_EXTERNAL_STORAGE`: To upload and download files.

## Documentation

This wrapper is designed to provide a native-like experience for the Gemini web interface. It uses `webview_flutter` for rendering and `permission_handler` to manage system access.

### Full Screen & Wake Lock
Configured in `lib/main.dart` using `SystemChrome` and `wakelock_plus`.

### Platform Configurations
- **Android:** Permissions are declared in `AndroidManifest.xml` and requested at runtime.
- **iOS:** Usage descriptions are provided in `Info.plist`.

---
Developed for personal private use.
