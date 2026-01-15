# AI Toolkit - Mono-repo

Schaalbare AI Toolkit applicatie met Flutter (Android + macOS) en FastAPI backend.

## Structuur

```
ai_toolkit/
├── apps/
│   └── flutter_app/          # Flutter client app
└── services/
    └── api/                   # FastAPI backend
```

## Quick Start

### 1. Database opstarten

```bash
docker-compose up -d
```

Dit start PostgreSQL met pgvector extensie.

### 2. Backend opstarten

```bash
cd services/api
python -m venv venv
source venv/bin/activate  # Op Windows: venv\Scripts\activate
pip install -e .
uvicorn app.main:app --reload
```

Zie `services/api/README.md` voor details.

### 3. Flutter app opstarten

```bash
cd apps/flutter_app
flutter pub get
flutter run
```

Zie `apps/flutter_app/README.md` voor details.

## Environment Variabelen

Zie `.env.example` bestanden in:
- `services/api/.env.example` - Backend configuratie
- `apps/flutter_app/.env.example` - Client configuratie

## Development Workflow

1. Start database: `docker-compose up -d`
2. Run migrations: `cd services/api && alembic upgrade head`
3. Start backend: `cd services/api && uvicorn app.main:app --reload`
4. Start Flutter: `cd apps/flutter_app && flutter run`

## Tech Stack

- **Client**: Flutter + Riverpod + go_router
- **Backend**: FastAPI + SQLAlchemy + Alembic
- **Database**: PostgreSQL + pgvector
- **Auth**: Supabase JWT
- **Storage**: Supabase Storage

