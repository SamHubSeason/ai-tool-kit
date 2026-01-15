# Setup Instructies

## Volledige Setup Stap-voor-Stap

### 1. Database Opstarten

```bash
cd ai_toolkit
docker-compose up -d
```

Wacht tot de database klaar is (ongeveer 10 seconden).

### 2. Backend Setup

```bash
cd services/api

# Maak virtual environment
python -m venv venv
source venv/bin/activate  # Op Windows: venv\Scripts\activate

# Installeer dependencies
pip install -e .

# Maak .env bestand (kopieer .env.example als die bestaat, anders maak handmatig)
# Zie services/api/.env.example voor template

# Run migrations
alembic upgrade head

# Start server
uvicorn app.main:app --reload
```

Backend draait nu op `http://localhost:8000`

**Test backend:**
```bash
curl http://localhost:8000/health
curl http://localhost:8000/api/v1/tools
```

### 3. Flutter App Setup

```bash
cd apps/flutter_app

# Installeer dependencies
flutter pub get

# Maak .env bestand
# Zie apps/flutter_app/.env.example voor template
# Zet API_BASE_URL=http://localhost:8000

# Run app
flutter run
```

**Voor Android emulator:** Gebruik `http://10.0.2.2:8000` in plaats van `localhost`

**Voor fysiek apparaat:** Gebruik je computer's IP adres (bijv. `http://192.168.1.100:8000`)

## Environment Variabelen

### Backend (.env in services/api/)

```env
DATABASE_URL=postgresql+asyncpg://ai_toolkit:ai_toolkit_dev@localhost:5432/ai_toolkit
SUPABASE_PROJECT_URL=https://your-project.supabase.co
SUPABASE_JWT_SECRET=your-jwt-secret-here
OPENAI_API_KEY=sk-your-key-here
OPENAI_MODEL=gpt-4o-mini
APP_ENV=development
LOG_LEVEL=INFO
```

### Flutter (.env in apps/flutter_app/)

```env
API_BASE_URL=http://localhost:8000
```

## Testing zonder OpenAI Key

De backend werkt ook zonder `OPENAI_API_KEY` - het retourneert dan stub responses zodat je de app flow kunt testen.

## Testing zonder Supabase Token

Voor development kan je tijdelijk de auth check uitschakelen of een test token gebruiken. Zie `services/api/app/core/security.py`.

**Test met curl:**
```bash
# Zonder auth (werkt alleen voor GET /tools)
curl http://localhost:8000/api/v1/tools

# Met auth token (vervang YOUR_TOKEN)
curl -H "Authorization: Bearer YOUR_TOKEN" http://localhost:8000/api/v1/runs
```

## Troubleshooting

### Database connection errors
- Controleer of docker-compose draait: `docker ps`
- Controleer DATABASE_URL in .env

### Flutter kan backend niet bereiken
- Android emulator: gebruik `10.0.2.2` in plaats van `localhost`
- Fysiek apparaat: gebruik computer IP adres
- Controleer firewall instellingen

### Migration errors
- Zorg dat database draait
- Controleer DATABASE_URL
- Probeer: `alembic downgrade -1` en dan `alembic upgrade head`

### Import errors in Python
- Zorg dat je in virtual environment bent: `source venv/bin/activate`
- Herinstalleer: `pip install -e .`

