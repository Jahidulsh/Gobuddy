<a href="https://jahidulsh.github.io/#gobuddy"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/desk-dark.webp"><img src="docs/desk-light.webp" alt="A phone on a wooden stand that shows a trip with three stops on a map" width="100%"></picture></a>

# GoBuddy

A travel assistant app for Bangladesh. Travellers can search places, plan a trip day by day, track a budget, save favourites, browse tour packages and ask an AI chat for travel advice.

Team university project (SDP-300, BUBT), 2026.

**My part (Md. Jahidul Islam Shihab):** I worked on the Flutter frontend, the FastAPI backend and the SQLite database.

## Built with

| Layer | Technology |
| :-- | :-- |
| Mobile app | Flutter, Dart |
| Backend | Python, FastAPI, 27 REST endpoints |
| Database | SQLite, 9 tables |
| Passwords | bcrypt hashing through passlib |
| AI chat | Groq API, model `openai/gpt-oss-20b` (you can change it in `.env`) |

## Database

```mermaid
erDiagram
    users ||--o| user_names : "has name"
    users ||--o| user_avatars : "picks"
    avatars ||--o{ user_avatars : "used by"
    users ||--o{ expenses : "records"
    users ||--o{ itineraries : "plans"
    users ||--o{ favourites : "saves"
    locations ||--o{ favourites : "saved as"
    tour_packages {
        text city
        text hotel
        text budget
    }
```

The full schema with sample places and packages is in [`gobuddy_backend/gobuddy_schema.sql`](gobuddy_backend/gobuddy_schema.sql).

## Run it on Windows

**1. Backend**

```powershell
cd gobuddy_backend
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Open `.env` and add your own [Groq API key](https://console.groq.com/keys). Never commit this file.

Create the database with the sample places, once, then start the server:

```powershell
python -c "import sqlite3; sqlite3.connect('gobuddy.db').executescript(open('gobuddy_schema.sql', encoding='utf-8').read())"
python app.py
```

The API opens at `http://localhost:5000`, and its documentation at `http://localhost:5000/docs`.

**2. Mobile app**

```powershell
flutter pub get
flutter run
```

On a real phone, first change the address in `lib/config.dart`.

## Known limits

- The API does not use login tokens yet, so it is for local use and demos only.
- Registration accepts Gmail addresses only.

## Credits

Place and avatar pictures load from their original websites and belong to their owners. They are used here for a student demo.
