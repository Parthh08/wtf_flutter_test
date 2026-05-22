# Architectural Decision Records (ADRs)

## #1 State Management
**Decision:** We chose **Riverpod**.
**Rationale:** Riverpod provides a robust, testable, and scalable way to manage state and dependency injection. It handles async data (Futures, Streams) exceptionally well, which is critical for real-time chat and video calling events. It enforces immutability and catches provider errors at compile-time better than `provider`.

## #2 Storage
**Decision:** We chose **Hive** for local caching, supplemented by **WebSockets** for the "in-memory stream layer".
**Rationale:** The assessment requires an in-memory stream layer with local storage. Since two *separate apps* need to talk to each other to demonstrate Chat and Call Scheduling locally, true inter-process communication on emulators is difficult without a backend. A lightweight Node.js WebSocket server bridges this gap perfectly while keeping the solution "local-first". Hive will cache the data locally so it persists across restarts.

## #3 RTC Strategy
**Decision:** We chose the **100ms SDK** with a custom local Token Server.
**Rationale:** This is a hard requirement of the assessment. The token server runs locally and securely signs JWT tokens using the App Access Key and Secret. The Flutter apps connect via `hmssdk_flutter`.
