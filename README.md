# 🎨 Skribbl Clone - Real-Time Multiplayer Drawing & Guessing Game

A full-stack, real-time multiplayer drawing and word-guessing game inspired by **Skribbl.io**, built with **Flutter** for cross-platform clients (Android & Web) and **Node.js + Socket.io** for instant low-latency communication.

## ✨ Key Features

- **Real-Time Canvas Synchronization:** Instant stroke broadcasting across all connected players using Flutter `CustomPainter` and `Socket.io`.
- **Custom Brush Controls:** Dynamic color picker (`flutter_colorpicker`), adjustable stroke width slider, and one-tap canvas clearing.
- **Room & Lobby Management:** Create custom game rooms with configurable max rounds and player limits, or join existing rooms seamlessly.
- **Live Guessing & Scoring System:** Real-time chat with automatic word matching, speed-based point calculation, and input locking upon guessing correctly.
- **Automated Turn & Round Engine:** 60-second countdown timer per turn with automatic role switching between drawer and guessers.
- **Live Leaderboard:** In-game scoreboard drawer and final winner podium screen at the end of all rounds.

## 🛠️ Tech Stack

- **Frontend:** Flutter, Dart, `CustomPainter`, `socket_io_client`, `flutter_colorpicker`
- **Backend:** Node.js, Express.js, Socket.io
- **Database:** MongoDB & Mongoose

## 🚀 Getting Started

### 1. Backend Setup
```bash
cd server
npm install
npm run dev
```

### 2. Frontend Setup
```bash
flutter pub get
flutter run
```
*(Note: Update the server IP address in `lib/paint_screen.dart` to match your local network IPv4 address or deployed server URL).*

## 👨‍💻 Author
**Mahmoud ElAttar**  
[GitHub Profile](https://github.com)
