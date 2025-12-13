# VibzCheck

VibzCheck is a collaborative, real-time playlist app for Android built with Flutter, Firebase, and the Spotify Web API. Create shared playlists, search Spotify, queue tracks, vote, and chat in real time.

## Prerequisites
- Flutter 3.9+ with Android toolchain
- Firebase project already configured for Android (FlutterFire) with Firestore and Auth enabled
- Spotify application (Web API) with Client Credentials

## Firebase setup (Android)
Firebase is already wired via `firebase_options.dart`. Ensure your `google-services.json` is in `android/app/` and that Firebase Auth + Firestore are enabled in the console. No additional FlutterFire commands are required.

## Environment variables (.env)
Create a `.env` file at the project root:
```
SPOTIFY_CLIENT_ID=your_spotify_client_id
SPOTIFY_CLIENT_SECRET=your_spotify_client_secret
```
These are used for Spotify Client Credentials. Do not commit your secrets.

## Running the app
```
flutter pub get
flutter run
```
The app targets Android only.

## Features
- Email/password auth (register, login, logout) with Firebase Auth
- Real-time playlists with Firestore streams
- Create/join playlists by code
- Spotify search (Client Credentials flow) with mood tagging via audio features
- Shared queue with voting, now playing highlight, and status tags
- Real-time chat per playlist
- Profile screen with logout

## Architecture
- `lib/models/` – data models for playlists, queue items, chat messages, Spotify tracks
- `lib/services/` – AuthService, FirestoreService, SpotifyService
- `lib/screens/` – UI screens (splash, auth, dashboard, playlist room, add track, profile)
- `lib/widgets/` – shared widgets (currently minimal)
- Providers wire services into the widget tree in `main.dart`.

## Testing
- Unit: vote sorting logic for queue items (`test/vote_sorting_test.dart`)
- Widget: login form validation (`test/login_screen_test.dart`)
Run tests with `flutter test`.
