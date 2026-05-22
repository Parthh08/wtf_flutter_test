# AI Ledger

This document tracks all AI usage during the development of this project, as required by the assessment.

## Main Prompts & Generation

| Prompt # | Tool | Intent | Output Snippet/Summary | Commit/Location |
| :--- | :--- | :--- | :--- | :--- |
| 1 | AI Agent (Gemini 3.1 Pro) | "Create Node.js token server with websockets for real-time signaling" | Generated `server.js` with Express and `ws` | Initial Token Server Commit |
| 2 | AI Agent (Gemini 3.1 Pro) | "Scaffold the flutter apps and shared package using flutter create" | Generated `guru_app`, `trainer_app`, `shared` | Initial Flutter Commit |
| 3 | AI Agent (Gemini 3.1 Pro) | "create a config file in which I need to put everything like configuring firebase/100ms... Create a TODO file as well..." | Generated `global_config.env` and `TODO_SETUP.md` | Configuration & Setup Commit |
| 4 | AI Agent (Gemini 3.1 Pro) | "Should I keep the same firebase project for both apps?" | Advised on using a single Firebase project for Auth and Chat across both apps to share user data | Architecture Discussion |
| 5 | AI Agent (Gemini 3.1 Pro) | "Polish the UI of both the apps, make it attractive and interactive without changing the logic" | Implemented theming, custom color palettes, and interactive elements across both apps | UI Polish Commit |

## Debugging with AI

**Issue #1: Signaling Transport Failure**
* **Error/Observation**: WebSockets were being used for signaling, but call requests and sessions were not being reliably received in the trainer app.
* **Prompt**: "the call requests and sessions should be using the firbease firestore to store and load from firestore. it is being sent with websockets but not getting received in the trainer app"
* **AI Steps to Fix**:
  1. Identified that replacing transient WebSockets with persistent Firestore documents would resolve the delivery failure.
  2. Updated `CallService` in the `shared` package to write call requests to a `call_sessions` Firestore collection.
  3. Modified the `CallProvider` in both apps to listen to Firestore document streams instead of WebSocket events.
  4. Implemented state synchronization where creating or updating a Firestore document triggers the incoming call UI in the receiving app.

## Refactor with AI

**Refactor #1: UI Polish & Modernization**
* **Intent**: Enhance the visual appeal of the applications without altering the underlying business logic.
* **Prompt**: "Polish the UI of both the apps, make it attractive and interactive without changing the logic"
* **Before**: Applications used default Flutter Material scaffolding, standard flat colors, basic typography, and lacked micro-interactions or transitions.
* **After**: 
  * Implemented a cohesive design system across both apps using a shared theme.
  * Added dynamic styling including smooth gradients and modern typography.
  * Introduced interactive micro-animations (e.g., hover/tap feedback on list items and buttons).
  * Refactored existing widgets to utilize the new design tokens while strictly preserving all `Riverpod` state management and routing logic.
