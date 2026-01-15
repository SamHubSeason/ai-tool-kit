# AI Toolkit Flutter App

Flutter applicatie voor de AI Toolkit.

## Setup

### 1. Flutter Installatie

Zorg dat Flutter geïnstalleerd is:
```bash
flutter --version
```

### 2. Dependencies Installeren

```bash
flutter pub get
```

### 3. Environment Configuratie

Kopieer `.env.example` naar `.env`:
```bash
cp .env.example .env
```

Pas `API_BASE_URL` aan naar je backend URL (standaard: `http://localhost:8000`).

**Belangrijk**: Voeg `.env` toe aan `pubspec.yaml` onder `assets:` (al gedaan).

### 4. App Run

Voor Android:
```bash
flutter run
```

Voor macOS:
```bash
flutter run -d macos
```

## Project Structuur

```
lib/
├── core/              # Config, HTTP, routing, errors
├── features/
│   ├── auth/         # Authenticatie (placeholder)
│   ├── tools/        # Tool catalog en detail
│   ├── runner/       # Tool execution en resultaten
│   └── history/      # Run geschiedenis
└── shared/           # Gedeelde widgets en theme
```

## Features

### MVP Features

- ✅ Tool catalog (grid view)
- ✅ Tool detail met dynamisch form
- ✅ Tool execution met loading states
- ✅ Result rendering (text output)
- ✅ Run history
- ⏳ Auth (placeholder - backend ondersteunt JWT)

### Toekomstige Features

- Supabase auth integratie
- File upload/download
- Offline caching
- Push notifications

## Development

### Hot Reload

Tijdens development:
```bash
flutter run
```

Druk `r` voor hot reload, `R` voor hot restart.

### Build

Release build:
```bash
flutter build apk        # Android
flutter build appbundle  # Android App Bundle
flutter build macos      # macOS
```

## Troubleshooting

### API Connection Issues

- Controleer of backend draait op `http://localhost:8000`
- Voor Android emulator: gebruik `http://10.0.2.2:8000` in plaats van `localhost`
- Voor fysiek apparaat: gebruik je computer's IP adres

### Environment Variables

Zorg dat `.env` in de root van `flutter_app/` staat en correct geconfigureerd is.

