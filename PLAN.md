# PDF Audio Player - Implementation Plan

## Current State
The Flutter project has the core architecture already implemented:
- **PDFService** (`lib/services/pdf_service.dart`): Loads PDF and extracts text per page using Syncfusion
- **TTSService** (`lib/services/tts_service.dart`): Offline TTS using flutter_tts with play/pause/stop/speed control
- **BookmarkService** (`lib/services/bookmark_service.dart`): Saves/loads bookmarks using SharedPreferences
- **AudioPlayerProvider** (`lib/providers/audio_player_provider.dart`): State management connecting all services
- **HomeScreen** (`lib/screens/home_screen.dart`): File picker and bookmarks list UI

## What's Missing
1. **main.dart** - Still has the default Flutter counter example, needs to wire up Provider and HomeScreen
2. **PDFViewerScreen** - Referenced in HomeScreen but doesn't exist - this is the main playback UI

## Implementation Tasks

### 1. Update `lib/main.dart`
- Remove default counter example
- Add ChangeNotifierProvider for AudioPlayerProvider
- Set HomeScreen as the home widget
- Initialize the provider on app startup

### 2. Create `lib/screens/pdf_viewer_screen.dart`
The PDF viewer screen needs:
- PDF viewer using SyncfusionFlutterPdfViewer showing the current page
- Page number display and navigation (previous/next buttons)
- Audio playback controls:
  - Play/Pause button
  - Stop button
  - Speed control slider (0.5x - 2.0x)
- Progress indicator for current page being read
- Bookmark save button
- Close PDF button

## Files to Modify
1. `lib/main.dart` - Replace default code with Provider setup
2. `lib/screens/pdf_viewer_screen.dart` - **Create new** - PDF viewer with audio controls

## Verification
1. Run `flutter pub get` to ensure dependencies are installed
2. Run `flutter run` on Windows/Android/iOS
3. Test flow:
   - Open a PDF file
   - Verify PDF pages display correctly
   - Select a page and tap play
   - Verify offline TTS reads the page content
   - Test pause/resume/stop controls
   - Test speed adjustment
   - Save a bookmark and verify it appears on home screen
