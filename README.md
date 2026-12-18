# 🌌 ORBIT — Your Life. In Sync.

**ORBIT** is a cross-platform personal productivity and lifestyle management application built using Flutter and FastAPI. It helps users organize their daily schedules, track sleep patterns, monitor productivity, and understand their consistency through analytics.

ORBIT focuses on making everyday planning simple, organized, and meaningful.

## 🚀 Live Deployment

| Component | Technology | Status |
|---|---|---|
| Frontend | Flutter Web | 🟢 Deployed |
| Backend | FastAPI | 🟢 Deployed |
| Database | Neon PostgreSQL | 🟢 Connected |
| Hosting | Vercel | 🟢 Active |

**Live Application:**  
https://orbit-app-steel.vercel.app

**Backend API:**  
https://orbit-backend-phi.vercel.app

**API Documentation (Swagger):**  
https://orbit-backend-phi.vercel.app/docs

**Backend Health Check:**  
https://orbit-backend-phi.vercel.app/health

---

## ✨ Features

### 📅 Personal Schedule Management
- Create, edit, and delete daily activities.
- Organize activities by category.
- Set activity dates and time slots.
- Assign priorities to activities.
- Repeat activities across multiple days.
- Track task status:
  - Pending
  - Done
  - Not Done
  - Skipped

### 😴 Sleep Tracker
- Manually record bedtime and wake-up time.
- Track sleep duration.
- Record sleep quality.
- Add personal notes about sleep patterns.

### 📊 Productivity Analytics
- Monthly activity statistics.
- Activity completion rate.
- Activity-wise performance tracking.
- Current and best completion streaks.
- 30-day consistency tracking.
- Selectable 12-week stability trend.
- Dynamic activity calendar based on actual scheduled activities.

### 🎨 User Interface
- Modern and responsive Flutter interface.
- Light and dark themes.
- Interactive dashboard.
- Calendar-based scheduling.
- Cross-platform architecture (Android + Web).

---

## 🧠 Dynamic Analytics System

ORBIT automatically generates analytics using the user's actual activity history.

Whenever a new activity is created in My Schedule:

1. The activity is stored in PostgreSQL.
2. Its title automatically appears in the Analytics section.
3. Completion status is reflected in performance statistics.
4. Daily activity records contribute to consistency calculations.
5. Streaks and stability trends are updated using activity history.

The analytics system supports a historical date range of up to ten years through the backend activity-list endpoint.

---

## 🏗️ Technology Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter |
| Programming Language | Dart |
| Backend | Python |
| Backend Framework | FastAPI |
| Database | PostgreSQL |
| Database Hosting | Neon |
| ORM | SQLAlchemy |
| API Communication | REST API |
| Frontend Hosting | Vercel |
| Backend Hosting | Vercel |
| API Documentation | Swagger / OpenAPI |

---

## 📁 Project Architecture

```text
ORBIT/
│
├── app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   ├── widgets/
│   │   ├── services/
│   │   └── ...
│   │
│   ├── web/
│   ├── android/
│   └── pubspec.yaml
│
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── models/
│   │   ├── routes/
│   │   ├── schemas/
│   │   └── ...
│   │
│   ├── requirements.txt
│   └── .env.example
│
└── README.md
```

*Note: This represents the high-level project structure.*

---

## ⚙️ Local Development Setup

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd ORBIT
```

### 2. Backend Setup

Python 3.12 is recommended.

```powershell
cd backend

py -3.12 -m venv .venv

.\.venv\Scripts\Activate.ps1

python -m pip install -r requirements.txt
```

Create your environment file:

```powershell
copy .env.example .env
```

Configure your database connection and other required environment variables.

Start the backend:

```powershell
uvicorn app.main:app --reload
```

Backend:

`http://127.0.0.1:8000`

Swagger Documentation:

`http://127.0.0.1:8000/docs`

### 3. Frontend Setup

Open another terminal:

```powershell
cd app

flutter pub get
```

Run the application:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

---

## 🗄️ Database Configuration

ORBIT uses **Neon PostgreSQL** for its deployed production database.

The backend connects to PostgreSQL through SQLAlchemy.

For local development, SQLite can be used as the default database if configured in the backend.

Example PostgreSQL connection format:

```env
DATABASE_URL=postgresql+psycopg://USER:PASSWORD@HOST/DATABASE?sslmode=require
```

Never commit database credentials, `.env` files, or production secrets to GitHub.

---

## ☁️ Deployment Architecture

ORBIT uses Vercel for hosting both the frontend and backend.

### Frontend Deployment
- Platform: Vercel
- Framework Preset: Other
- Root Directory: `app`
- Output Directory: `build/web`
- Build Command: Flutter Web Release Build

### Backend Deployment
- Platform: Vercel
- Framework: FastAPI
- Root Directory: `backend`
- Database: Neon PostgreSQL

The frontend communicates with the deployed backend through the configured `API_BASE_URL`.

Production API:

```text
https://orbit-backend-phi.vercel.app
```

Production Frontend:

```text
https://orbit-app-steel.vercel.app
```

---

## 🔌 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Backend health check |
| GET | `/activities` | Retrieve activities |
| POST | `/activities` | Create an activity |

The activity listing endpoint supports date-range filtering.

Example:

```http
GET /activities?start=2026-12-18&end=2026-12-19
```

For the complete API schema, visit:

https://orbit-backend-phi.vercel.app/docs

---

## 🔐 Current Development Scope

The current version focuses on:

- Personal scheduling.
- Activity management.
- Manual sleep tracking.
- Productivity analytics.
- PostgreSQL database integration.
- Cloud-based frontend and backend deployment.

**Currently excluded:**
- Login and registration functionality.
- AI Life Coach.
- Automated notifications.
- Password recovery and email verification.

These features may be considered for future development.

---

## 🔮 Future Improvements

- User authentication and individual user accounts.
- AI-powered personal productivity assistant.
- Automated reminders and notifications.
- Advanced sleep analysis.
- Improved productivity recommendations.
- Android application release.
- Enhanced personalization and reporting.

---

## 👨‍💻 Developer

**Vaibhav Mahajan**

Second Year Computer Engineering Student

GitHub: https://github.com/VaibhavMahajan12

---

## 📜 License

This project is currently developed as a personal development project. Licensing and distribution terms can be defined before public release.

---

<p align="center">
  <b>ORBIT — Your Life. In Sync. 🌌</b>
  <br>
  Plan better. Sleep better. Live better.
</p>
