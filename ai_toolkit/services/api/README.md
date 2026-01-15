# AI Toolkit API

FastAPI backend voor de AI Toolkit applicatie.

## Setup

### 1. Virtual Environment

```bash
python -m venv venv
source venv/bin/activate  # Op Windows: venv\Scripts\activate
```

### 2. Install Dependencies

```bash
pip install -e .
```

### 3. Environment Variabelen

Kopieer `.env.example` naar `.env` en vul de waarden in:

```bash
cp .env.example .env
```

Belangrijke variabelen:
- `DATABASE_URL`: PostgreSQL connection string
- `SUPABASE_PROJECT_URL`: Je Supabase project URL
- `SUPABASE_JWT_SECRET`: Je Supabase JWT secret
- `OPENAI_API_KEY`: OpenAI API key (optioneel voor MVP - stub responses worden gebruikt)

### 4. Database Migrations

Zorg dat PostgreSQL draait (via docker-compose):

```bash
cd ../..  # Naar root
docker-compose up -d
```

Run migrations:

```bash
alembic upgrade head
```

### 5. Start Server

```bash
uvicorn app.main:app --reload
```

De API is beschikbaar op `http://localhost:8000`

## API Endpoints

### Tools

- `GET /api/v1/tools` - Lijst van alle tools
- `GET /api/v1/tools/{tool_id}` - Tool details
- `POST /api/v1/tools/{tool_id}/run` - Run een tool

### Runs

- `GET /api/v1/runs` - Gebruiker's run history
- `GET /api/v1/runs/{run_id}` - Run details

### Health

- `GET /health` - Health check

## Authentication

Alle endpoints behalve `/health` en `/api/v1/tools` (GET) vereisen authenticatie via Bearer token:

```bash
curl -H "Authorization: Bearer YOUR_SUPABASE_JWT" http://localhost:8000/api/v1/runs
```

## Testing zonder Supabase Token

Voor development kan je tijdelijk de auth check uitschakelen of een test token gebruiken. Zie `app/core/security.py` voor JWT verificatie logica.

## Development

### Nieuwe Migration

```bash
alembic revision --autogenerate -m "description"
alembic upgrade head
```

### Logs

Logs worden naar stdout gestuurd. Gebruik `LOG_LEVEL=DEBUG` in `.env` voor meer details.

