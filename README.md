# FinTrack - Personal Finance Mobile Application

## Mobile Track: Flutter

FinTrack is a comprehensive personal finance tracker built with a **Node.js/Express** backend and a **Flutter** mobile client. It features offline-first data synchronization, biometric authentication, push notifications, and rich data visualization.

## Repository Structure

```
├── backend/          # Node.js + Express + TypeScript backend
│   ├── prisma/       # Prisma schema and migrations
│   └── src/          # Source code
├── mobile/           # Flutter mobile application
│   ├── lib/          # Dart source code
│   └── test/         # Unit tests
├── docker-compose.yml
└── README.md
```

## Prerequisites

- **Node.js** 18+ and npm
- **Flutter SDK** 3.19+
- **PostgreSQL** 15+ (or Docker)
- **Firebase** project (for push notifications)

## Backend Setup

```bash
# 1. Start PostgreSQL (via Docker)
docker-compose up -d

# 2. Install dependencies
cd backend
npm install

# 3. Set up environment variables
cp .env.example .env
# Edit .env with your database URL and JWT secrets

# 4. Run database migrations
npx prisma migrate dev

# 5. Start the development server
npm run dev
```

The backend runs at `http://localhost:3000` by default.

### Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://fintrack:fintrack@localhost:5432/fintrack` |
| `JWT_ACCESS_SECRET` | Secret for access tokens | (generate a random string) |
| `JWT_REFRESH_SECRET` | Secret for refresh tokens | (generate a random string) |
| `PORT` | Server port | `3000` |
| `FIREBASE_PROJECT_ID` | Firebase project ID | (from Firebase console) |

### Running Backend Tests

```bash
cd backend
npm test
```

## Mobile Setup (Flutter)

```bash
# 1. Install dependencies
cd mobile
flutter pub get

# 2. Generate Drift database code
dart run build_runner build --delete-conflicting-outputs

# 3. Run the app
flutter run
```

### Running Mobile Tests

```bash
cd mobile
flutter test
```

## API Documentation

All API routes are prefixed with `/api/v1`. See the backend source code for full route documentation.

### Authentication
- `POST /api/v1/auth/register` — Register new user
- `POST /api/v1/auth/login` — Login
- `POST /api/v1/auth/refresh` — Refresh access token
- `POST /api/v1/auth/logout` — Logout
- `GET /api/v1/auth/me` — Get current user profile
- `PATCH /api/v1/auth/me` — Update profile

### Resources
- `/api/v1/accounts` — Account management
- `/api/v1/categories` — Category management
- `/api/v1/transactions` — Transaction management
- `/api/v1/budgets` — Budget management
- `/api/v1/goals` — Financial goal management

## Features

- 🔐 JWT authentication with automatic token refresh
- 🔒 Biometric authentication (FaceID/TouchID)
- 📱 Cross-platform (iOS & Android)
- 📴 Offline-first architecture with background sync
- 📊 Interactive charts and analytics
- 💰 Budget tracking with alert notifications
- 🎯 Financial goal tracking
- 📤 CSV data export
- 🔔 Push notifications for budget alerts

## License

MIT
