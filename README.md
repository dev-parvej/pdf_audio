# PDF Audio Player

A Flutter application that reads PDF files aloud using offline text-to-speech (TTS). Designed for accessibility, it lets users listen to any PDF document with full playback controls, bookmarking, and voice customization.

## Features

- **PDF Viewing** -- Open and view PDF files with the built-in viewer
- **Text-to-Speech** -- Read any PDF page aloud using the device's native TTS engine (fully offline)
- **Playback Controls** -- Play, pause, resume, and stop audio playback
- **Speed Control** -- Adjust reading speed from 0.5x to 2.5x
- **Voice Selection** -- Choose from available system voices
- **Auto-Advance** -- Automatically moves to the next page when the current page finishes reading
- **Bookmarks** -- Save and manage reading positions across multiple PDFs
- **Auto-Restore** -- Remembers the last reading position for each PDF and restores it on reopen
- **Page Navigation** -- Navigate between pages with previous/next controls
- **Collapsible Controls** -- Audio control panel can be expanded or collapsed for a cleaner reading view

## Screenshots

<!-- Add screenshots here -->

## Tech Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter (Dart SDK ^3.9.2) |
| State Management | Provider |
| PDF Viewer | Syncfusion Flutter PDF Viewer |
| Text Extraction | Syncfusion Flutter PDF |
| Text-to-Speech | flutter_tts |
| File Picker | file_picker |
| Local Storage | shared_preferences |
| Design System | Material Design 3 |

## Project Structure

```
lib/
├── main.dart                          # App entry point, Provider setup, theming
├── providers/
│   └── audio_player_provider.dart     # Central state management (TTS, PDF, bookmarks)
├── screens/
│   ├── home_screen.dart               # File picker and bookmarks list
│   └── pdf_viewer_screen.dart         # PDF viewer with audio controls
└── services/
    ├── pdf_service.dart               # PDF loading and text extraction
    ├── tts_service.dart               # Text-to-speech engine wrapper
    └── bookmark_service.dart          # Bookmark persistence with SharedPreferences
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.9.2 or later)
- Android Studio / Xcode (for mobile builds)
- A device or emulator with a TTS engine installed

## Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd pdf_audio_player
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Building

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Release APK (specific ABI for smaller size)
flutter build apk --release --target-platform android-arm64
```

### iOS

```bash
flutter build ios --release
```

### Web

```bash
flutter build web
```

### Windows / macOS / Linux

```bash
flutter build windows
flutter build macos
flutter build linux
```

## Supported Platforms

| Platform | Status |
|----------|--------|
| Android  | Supported |
| iOS      | Supported |
| Web      | Supported |
| Windows  | Supported |
| macOS    | Supported |
| Linux    | Supported |

## License

This project is private and not published to pub.dev.
