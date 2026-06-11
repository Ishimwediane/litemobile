# Image Analyzer — Flutter App

An AI-powered image analyzer app. Upload from gallery or take a photo, ask a question, and get AI analysis.

---

## Setup & Run

### 1. Install Flutter
If you haven't already: https://docs.flutter.dev/get-started/install

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
# Android
flutter run

# iOS
flutter run -d ios
```

---

## Project structure

```
lib/
  main.dart                    # App entry point
  screens/
    home_screen.dart           # Main page (upload, analyze, results)
  widgets/
    upload_zone.dart           # Image upload/preview area
    image_source_sheet.dart    # Camera vs Gallery bottom sheet
    result_card.dart           # AI result display card
  services/
    analyzer_service.dart      # API service (mock + real backend)
```

---

## Connecting your backend

Open `lib/services/analyzer_service.dart` and:

1. Set `useMock = false`
2. Set `backendUrl` to your API endpoint

Your API should accept `POST multipart/form-data`:
- `image` — the image file
- `prompt` — the user's question

And return JSON:
```json
{
  "description": "A golden retriever on green grass...",
  "tags": ["dog", "animal", "outdoor"],
  "objects": ["Golden Retriever", "Grass"],
  "confidence": 97
}
```

---

## Features
- Upload from gallery
- Take photo with camera
- Custom prompt input
- Loading state with spinner
- Result card with tags and detected objects
- Mock mode for testing UI without backend

---

## Demo Credentials
Use the following credentials to log in to the mobile app in demo mode:
- **Phone number**: `0788123456`
- **Password**: `password123`

