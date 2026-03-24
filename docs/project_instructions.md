# ZenBean Project Instructions

## 1. Executive Summary & Tech Stack
- **Frontend**: Flutter (v3.30+ with Impeller renderer for 120Hz smooth animations).
- **Logic Core**: Rust (via flutter_rust_bridge) to handle data models, encryption, and sync logic.
- **Backend/Storage**: 
  - Local: SQLite (via Rust rusqlite) for instant, offline-first performance.
  - Cloud: Firebase Firestore (for cross-device sync) + Firebase Auth.
- **IDE**: Google Antigravity (using Planning Mode + Copilot for implementation).

## 2. Core Feature Requirements
- **Mood Grid**: A monthly calendar where each day is a "bean."
- **The "Check-in" Flow**:
  - Select 1 of 5 "Bean" moods (Animated SVG/Rive).
  - Select 3-5 activity stickers (Categories: Work, Health, Social, Food).
  - Optional text note + 1 image attachment.
- **Local-First Sync**: Data must be instantly saved to a local Rust-managed DB and synced to Firebase in the background.
- **No-Ads Architecture**: Hardcoded "Premium" status with no ad-sdk initialization.

## 3. System Architecture
- Instruction to AI Agent: "Initialize a Flutter project with a integrated Rust library using flutter_rust_bridge. Create a local-first architecture where the UI communicates with Rust via FFI, and Rust handles the persistence layer."

## 4. Deployment & Tools
- **Android**: Build via Gradle, targeting SDK 34+.
- **iOS**: Use CocoaPods to link the Rust static library (.a file).
- **CI/CD**: Use a simple GitHub Action to compile the Rust binary for both architectures.
