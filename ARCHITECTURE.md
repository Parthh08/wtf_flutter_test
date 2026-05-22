# Architecture

## Overview
This repository uses a monorepo structure with three main Flutter packages/directories and one Node.js server.

1. **shared**: A local Dart package containing Models, Data Models, Providers, and UI components shared across the member and trainer apps.
2. **guru_app**: The member-facing application.
3. **trainer_app**: The trainer-facing application.
4. **token_server**: A Node.js backend serving 100ms auth tokens and acting as a local WebSocket server for real-time app state synchronization.

## Communication
Since the assignment requested a local-first approach with "in-memory stream layer for live UX" while allowing apps to run simultaneously, a WebSocket server was chosen to pass messages (Chat, Session Logs, Call Requests) instantly between the two apps running on emulators or real devices.

## 100ms Integration
The `token_server` generates auth tokens using `jsonwebtoken`. The Flutter apps use the `hmssdk_flutter` package.
- **Room Lifecycle**: When a call is requested and approved, the trainer's action creates a RoomMeta entry that is broadcasted to the member.
- **Joining**: When it's time to join, both apps fetch a token from `/token` and join the 100ms room.
