# VibzCheck Testing Notes

Manual test passes to verify core flows on Android:

1. **Auth**
   - Launch app → Splash should route to login when signed out.
   - Register with email/password/display name → lands on dashboard and user doc is created in Firestore.
   - Logout from Profile and log back in with same credentials.

2. **Playlists**
   - From Dashboard, create a playlist; note the generated code. Ensure owner appears in memberUids and members subcollection.
   - Join the same playlist from another account using the code; member list should update.

3. **Queue + Spotify**
   - In a playlist room, tap Add song, search Spotify, and queue a track. Mood tag should populate (Hype/Chill/Happy/Sad/Unknown).
   - Observe the queue updating in real time on both devices.
   - Upvote/downvote a track; vote totals reorder accordingly.

4. **Now Playing + Status**
   - The top item (or item marked `playing` in Firestore) appears in the Now Playing card.

5. **Chat**
   - Send messages from two devices; messages should stream live with timestamps.

6. **Persistence**
   - Kill and relaunch the app; auth state persists and routes straight to Dashboard.

Automated tests:
- `flutter test` runs unit + widget suites.
