# Setup TODOs & Console Instructions

This document outlines the exact commands and console steps required to fully configure 100ms (for video calling) and Firebase (if you decide to use it for real-time chat/push notifications instead of the local WebSocket server).

## [ ] 1. 100ms Setup (Video Calls)
The 100ms SDK requires an Access Key and Secret to securely generate tokens on the local `token_server`.

**Console Steps:**
1. Go to the [100ms Dashboard](https://dashboard.100ms.live/).
2. Create a new workspace/project.
3. Choose **"Create a Custom App"** (or Video Conferencing template).
4. Set up roles: Ensure you have roles named `member` and `trainer` in the template configuration.
   - For `trainer`: enable "Can Unmute Audio/Video", "Can End Room".
   - For `member`: enable "Can Unmute Audio/Video".
5. Go to the **Developer** tab in the left sidebar.
6. Copy the **App Access Key** and **App Secret**.
7. Paste them into `global_config.env` (and `token_server/.env`).

## [ ] 2. Firebase Setup (Real-time Database & Push Notifications)
If you decide to migrate from the local Node.js WebSocket server to Firebase for cross-device Chat and Call Requests, follow these steps.

**Prerequisites:**
- Install Firebase CLI: `npm install -g firebase-tools`
- Install FlutterFire CLI: `dart pub global activate flutterfire_cli`

**Commands to run:**
```bash
# 1. Login to Firebase
firebase login

# 2. Initialize Firebase in the root folder (optional if only using Flutter)
firebase init

# 3. Configure Firebase for both Flutter apps
cd c:\wtf_flutter_test\guru_app
flutterfire configure

cd c:\wtf_flutter_test\trainer_app
flutterfire configure
```

**Console Steps:**
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Create a new project (e.g., `wtf-flutter-assessment`).
3. Enable **Firestore Database**:
   - Go to Firestore Database -> Create Database.
   - Start in **Test Mode** (or configure security rules allowing `member` and `trainer` access).
4. Enable **Authentication** (Optional, if you move away from the mock auth).
5. Ensure the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) were successfully placed in the respective app directories by the `flutterfire configure` command.

## [ ] 3. Running the Infrastructure
Once the consoles are set up and keys are pasted into the config:

```bash
# Start Token Server
cd token_server
npm install
node server.js

# Run Apps
cd guru_app && flutter run
cd trainer_app && flutter run
```
