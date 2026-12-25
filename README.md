# GoBuddy (SDP-300)

Cross-platform mobile application built with **Flutter** and backed by a **FastAPI** REST API with **SQLite** storage.

## Tech Stack
- **Frontend:** Flutter (Dart)
- **Backend:** Python, FastAPI, Uvicorn
- **Database:** SQLite (database files excluded from version control via `.gitignore`)

## Running Locally

### 1. Backend (FastAPI)

    cd gobuddy_backend
    pip install -r requirements.txt
    uvicorn main:app --reload

### 2. Mobile App (Flutter)

    flutter pub get
    flutter run
