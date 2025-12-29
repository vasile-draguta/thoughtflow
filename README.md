# ThoughtFlow

A mobile app for capturing and organizing thoughts with offline-first sync.

<img width="1312" height="1312" alt="CleanShot 2025-12-29 at 21 38 58@2x" src="https://github.com/user-attachments/assets/83518fdb-2354-418e-9ed7-55d4a129f4dc" />


## Features

- Create, read, update, and delete thoughts
- Track mood, topic, and intensity (1-5)
- Offline-first with automatic sync when online
- Core Data persistence (iOS)
- Express.js + Prisma backend with WebSocket support

## Structure

- `native/` - iOS Swift project (Xcode)
- `server/` - TypeScript backend with PostgreSQL

## Setup

**Server:**
```bash
cd server
npm install
cp .env.example .env  # configure database
npx prisma migrate dev
npm run dev
```

**iOS:** Open `native/native.xcodeproj` in Xcode
