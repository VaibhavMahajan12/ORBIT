# ORBIT — Your Life. In Sync.

Cross-platform Flutter app (Android + Web) with a FastAPI backend.

## Included in this first build
- Email/password registration and login (JWT authentication)
- Personal daily schedule with create, edit, delete
- Repeat activities daily for a week/month or across custom dates
- User-controlled task status: pending / done / not done / skipped
- Manual sleep logging (bedtime, wake time, quality, notes)
- Monthly analytics: completion rate, activity totals, sleep trend
- Responsive Flutter interface with light/dark theme
- PostgreSQL-ready backend; SQLite is used by default for local development

## Architecture
- `app/`: Flutter Android + Web client
- `backend/`: FastAPI REST API + SQLAlchemy
- User data is scoped to the authenticated account.

## 1. Run the backend locally (Windows PowerShell)
```powershell
cd backend
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload
```
API: http://127.0.0.1:8000  
API docs: http://127.0.0.1:8000/docs

Python 3.12 is recommended. Python 3.14 may have dependency compatibility issues.

## 2. Run the Flutter app
Install Flutter SDK and Android Studio (Android SDK), then:
```powershell
# Run these commands from the extracted ORBIT project folder:
cd app
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

If your terminal is already inside the `app` folder, **do not run `cd app` again**. Run only `flutter pub get` and `flutter run ...`. The Flutter project is already created; do not run `flutter create .` over it.
For Android emulator, use:
```powershell
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000
```
For a physical Android phone, set API_BASE_URL to your computer's LAN IP, e.g.
`http://192.168.1.10:8000` (both devices must be on the same Wi-Fi).

## 3. Database
Default local database: `backend/orbit.db` (created automatically).
For PostgreSQL, set `DATABASE_URL` in `backend/.env`, for example:
`postgresql+psycopg://orbit_user:password@localhost:5432/orbit`

Never commit `.env`, database files, or production secrets.

## 4. Build
Web:
```powershell
flutter build web --release --dart-define=API_BASE_URL=https://YOUR-API-DOMAIN
```
Android APK:
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-API-DOMAIN
```
The APK and web build require a deployed HTTPS backend to sync between devices.

## Current scope
The AI Coach is intentionally excluded. This build focuses on scheduling, manual sleep logging, and analytics (single-user local mode; login/authentication disabled). Reliable scheduled notifications, password reset/email verification, recurring-series editing, and production deployment are follow-on milestones.

## Important
This is the first runnable cross-platform foundation, not yet a public production deployment.
Before public launch, configure HTTPS hosting, managed PostgreSQL, secret management,
rate limiting, backups, email verification/password reset, privacy policy, and Android
notification permissions. The AI Coach is intentionally excluded for now.

## Dynamic activity analytics update

The Analytics page now derives its activity rows from the user's actual scheduled activity titles. Adding a new activity in My Schedule automatically creates a corresponding row in the monthly activity calendar and an entry in Activity Goal Performance. Check-ins are reflected using the saved status (`done`, `not_done`, `skipped`, or `pending`). The page also calculates current/best completed-day streaks, 30-day consistency, and a selectable 12-week stability trend from the user's activity history. The backend activity list endpoint accepts up to ten years of history for these calculations.

After replacing the project, run `flutter pub get` in `ORBIT/app`, and restart the FastAPI backend so the updated date-range limit is active.
