# ThoughtFlow

A mobile app for capturing and organizing thoughts with offline-first sync.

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
