import sqlite3
import re
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware
from passlib.context import CryptContext
import uvicorn
import requests
from typing import List
import os

# --- ENVIRONMENT SETUP ---
# Attempt to load environment variables from a .env file if python-dotenv is installed
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    print("python-dotenv not installed. Skipping .env file loading.")

# Initialize the FastAPI application
app = FastAPI()

# --- PASSWORD HASHING SETUP ---
# Using bcrypt for securely hashing and verifying passwords
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# --- CORS MIDDLEWARE ---
# Allows cross-origin requests from any domain (useful for connecting frontends)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- GROQ AI CONFIGURATION ---
# Fetch the Groq API key from environment variables
GROQ_API_KEY = os.getenv("GROQ_API_KEY", "")
GROQ_API_URL = "https://api.groq.com/openai/v1/chat/completions"
# Groq switched off llama-3.1-8b-instant on 16 August 2026. This is the replacement that Groq recommends.
# If a model is switched off again, write another name into .env. No code change is needed.
GROQ_MODEL = os.getenv("GROQ_MODEL", "openai/gpt-oss-20b")
# This model thinks before it answers. "low" keeps the answers quick and complete.
MODEL_OPTIONS = {"reasoning_effort": "low"} if "gpt-oss" in GROQ_MODEL else {}

if not GROQ_API_KEY:
    print("WARNING: GROQ_API_KEY not set! Please set it in your .env file")


# --- DATABASE INITIALIZATION ---
def init_db():
    """
    Initializes the SQLite database and creates all necessary tables if they do not exist.
    Tables include: users, user_names, locations, favourites, tour_packages,
    itineraries, expenses, avatars, and user_avatars.
    """
    conn = sqlite3.connect("gobuddy.db")
    cursor = conn.cursor()

    # User authentication table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL
        )
    ''')

    # User profile/names table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS user_names (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE NOT NULL,
            first_name TEXT DEFAULT '',
            last_name TEXT DEFAULT '',
            FOREIGN KEY (email) REFERENCES users (email)
        )
    ''')

    # General locations/destinations table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS locations (
            location_id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            location_address TEXT,
            category TEXT,
            image_url TEXT,
            description TEXT,
            rating REAL DEFAULT 0.0
        )
    ''')

    # User favourite locations
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS favourites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            location_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            location TEXT,
            category TEXT,
            image_url TEXT,
            description TEXT
        )
    ''')

    # Pre-made tour packages
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS tour_packages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            city TEXT UNIQUE NOT NULL,
            hotel TEXT,
            budget TEXT,
            places TEXT,
            restaurants TEXT,
            travel_way TEXT,
            image_url TEXT
        )
    ''')

    # User-saved itineraries
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS itineraries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            trip_name TEXT,
            destination TEXT,
            day TEXT,
            activity TEXT,
            cost TEXT
        )
    ''')

    # User expenses tracking
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT NOT NULL,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            FOREIGN KEY (email) REFERENCES users (email)
        )
    ''')

    # Available avatars for the app
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS avatars (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            avatar_name TEXT NOT NULL,
            avatar_link TEXT NOT NULL UNIQUE
        )
    ''')

    # Mapping users to their chosen avatars
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS user_avatars (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE NOT NULL,
            avatar_id INTEGER NOT NULL,
            FOREIGN KEY (email) REFERENCES users (email),
            FOREIGN KEY (avatar_id) REFERENCES avatars (id)
        )
    ''')

    conn.commit()
    conn.close()

# Run database initialization on startup
init_db()


# --- DATA MODELS (Pydantic) ---
# These models define the expected structure of incoming JSON requests.

class UserAuth(BaseModel):
    email: str
    password: str

class SearchRequest(BaseModel):
    query: str
    category: str = "All"

class UpdatePackageRequest(BaseModel):
    city: str
    hotel: str
    budget: str
    places: str
    restaurants: str
    travel_way: str

class UpdateProfileRequest(BaseModel):
    email: str
    firstName: str
    lastName: str
    class Config:
        populate_by_name = True

class ChangePasswordRequest(BaseModel):
    email: str
    current_password: str
    new_password: str

class ChatMessage(BaseModel):
    role: str
    content: str

class ChatRequest(BaseModel):
    messages: List[ChatMessage]


# --- HELPER FUNCTIONS ---

def is_valid_email(email: str) -> bool:
    """
    Validates if the provided email matches a standard Gmail format.
    """
    pattern = r'^[a-z0-9](\.?[a-z0-9]){5,}@gmail\.com$'
    return bool(re.match(pattern, email))

def get_db_connection():
    """
    Establishes and returns a connection to the SQLite database.
    Row factory is set to sqlite3.Row to allow column access by name.
    """
    conn = sqlite3.connect("gobuddy.db")
    conn.row_factory = sqlite3.Row
    return conn


# --- APPLICATION ROUTES (ENDPOINTS) ---

@app.get("/")
def home():
    """
    Root endpoint to verify the API is running.
    """
    return {"message": "GoBuddy AI Backend is Running!"}


# --- AI CHAT ENDPOINTS ---

@app.post("/ask-gobuddy")
async def ask_ai_with_history(chat_request: ChatRequest):
    """
    Handles conversational AI requests using the Groq API, supporting chat history.
    Extracts the system prompt (if any) and appends it to the first user message.
    """
    try:
        messages = chat_request.messages
        if not messages:
            return {"error": "No messages provided"}

        api_messages = []
        system_prompt = None

        # Process incoming messages to match Groq's expected format
        for msg in messages:
            if msg.role == "system":
                system_prompt = msg.content
            elif msg.role in ["user", "bot"]:
                role = "assistant" if msg.role == "bot" else "user"
                api_messages.append({"role": role, "content": msg.content})

        # Prepend system prompt to the first user message
        if system_prompt and api_messages:
            first_msg = api_messages[0]
            if first_msg["role"] == "user":
                api_messages[0]["content"] = f"{system_prompt}\n\n{first_msg['content']}"

        headers = {
            "Authorization": f"Bearer {GROQ_API_KEY}",
            "Content-Type": "application/json"
        }
        payload = {
            "model": GROQ_MODEL,
            **MODEL_OPTIONS,
            "messages": api_messages,
            "max_completion_tokens": 1000,
            "temperature": 0.6,
            "top_p": 0.8
        }

        # Make request to Groq
        response = requests.post(GROQ_API_URL, json=payload, headers=headers, timeout=30)

        if response.status_code == 200:
            data = response.json()
            reply = data.get("choices", [{}])[0].get("message", {}).get("content", "No response")
            return {"reply": reply}
        else:
            return {"error": f"Groq API Error: {response.status_code}"}
    except Exception as e:
        return {"error": f"AI Error: {str(e)}"}


@app.get("/ask-gobuddy")
async def ask_ai(prompt: str):
    """
    Handles simple, single-turn AI requests using a GET query parameter.
    """
    if not prompt:
        return {"error": "Prompt cannot be empty"}
    try:
        headers = {
            "Authorization": f"Bearer {GROQ_API_KEY}",
            "Content-Type": "application/json"
        }
        payload = {
            "model": GROQ_MODEL,
            **MODEL_OPTIONS,
            "messages": [{"role": "user", "content": prompt}],
            "max_completion_tokens": 1024,
            "temperature": 0.7
        }

        response = requests.post(GROQ_API_URL, json=payload, headers=headers, timeout=30)

        if response.status_code == 200:
            data = response.json()
            reply = data.get("choices", [{}])[0].get("message", {}).get("content", "No response")
            return {"reply": reply}
        else:
            return {"error": f"Groq API Error: {response.status_code}"}
    except requests.exceptions.Timeout:
        return {"error": "Request timeout: Backend is taking too long"}
    except requests.exceptions.RequestException as e:
        return {"error": f"AI Error: {str(e)}"}


# --- AUTHENTICATION & USER MANAGEMENT ---

@app.post("/register")
async def register(request_data: UserAuth):
    """
    Registers a new user by validating their email, checking password strength,
    hashing the password, and storing it in the database.
    """
    email = request_data.email.lower().strip()
    password = request_data.password

    # Validation checks
    if not is_valid_email(email):
        return {"status": "error", "message": "Invalid Gmail format!"}
    if len(password) < 8 or " " in password:
        return {"status": "error", "message": "Password must be 8+ chars & no spaces."}

    hashed_password = pwd_context.hash(password)
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("INSERT INTO users (email, password) VALUES (?, ?)", (email, hashed_password))
            conn.commit()
        return {"status": "success", "message": "Registration Successful!"}
    except sqlite3.IntegrityError:
        return {"status": "error", "message": "Email already exists!"}


@app.post("/login")
async def login(request_data: UserAuth):
    """
    Authenticates a user by comparing the provided password against the stored hashed password.
    """
    email = request_data.email.lower().strip()
    with get_db_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT password FROM users WHERE email=?", (email,))
        user = cursor.fetchone()

    # Verify password if user exists
    if user and pwd_context.verify(request_data.password, user[0]):
        return {"status": "success", "message": "Login Successful"}
    return {"status": "error", "message": "Invalid credentials"}


@app.post("/change_password")
async def change_password(data: ChangePasswordRequest):
    """
    Allows a user to change their password by verifying their current password first.
    """
    try:
        email = data.email.lower().strip()
        current_password = data.current_password
        new_password = data.new_password

        # Validate new password
        if len(new_password) < 8 or " " in new_password:
            return {"status": "error", "message": "Password must be 8+ chars & no spaces."}

        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT password FROM users WHERE email=?", (email,))
            user = cursor.fetchone()

            if not user:
                return {"status": "error", "message": "User not found"}
            if not pwd_context.verify(current_password, user[0]):
                return {"status": "error", "message": "Current password is incorrect"}

            # Hash new password and update
            hashed_new_password = pwd_context.hash(new_password)
            cursor.execute("UPDATE users SET password=? WHERE email=?", (hashed_new_password, email))
            conn.commit()

        return {"status": "success", "message": "Password changed successfully!"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.post("/delete_account")
async def delete_account(data: dict):
    """
    Permanently deletes a user's account and completely cascades the deletion
    to all associated user data (avatars, itineraries, expenses, etc.).
    """
    try:
        email = data.get("email", "").lower().strip()
        password = data.get("password", "")

        if not email or not password:
            return {"status": "error", "message": "Email and password required"}

        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT password FROM users WHERE email=?", (email,))
            user = cursor.fetchone()

            if not user:
                return {"status": "error", "message": "User not found"}
            if not pwd_context.verify(password, user[0]):
                return {"status": "error", "message": "Incorrect password"}

            # Delete all user-associated records across tables
            cursor.execute("DELETE FROM user_avatars WHERE email=?", (email,))
            cursor.execute("DELETE FROM user_names WHERE email=?", (email,))
            cursor.execute("DELETE FROM favourites WHERE user_email=?", (email,))
            cursor.execute("DELETE FROM itineraries WHERE user_email=?", (email,))
            cursor.execute("DELETE FROM expenses WHERE email=?", (email,))
            cursor.execute("DELETE FROM users WHERE email=?", (email,))
            conn.commit()

        return {"status": "success", "message": "Account deleted successfully"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


# --- PACKAGES & LOCATIONS ---

@app.get("/get_all_packages")
async def get_all_packages():
    """
    Retrieves all available tour packages from the database.
    """
    with get_db_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT * FROM tour_packages")
        rows = cursor.fetchall()
        return [dict(row) for row in rows]


@app.post("/update_package")
async def update_package(data: UpdatePackageRequest):
    """
    Updates the details of a specific tour package based on the city name.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute('''
                UPDATE tour_packages 
                SET hotel=?, budget=?, places=?, restaurants=?, travel_way=? 
                WHERE city=?''', (data.hotel, data.budget, data.places, data.restaurants, data.travel_way, data.city))
            conn.commit()
        return {"status": "success", "message": f"Package for {data.city} updated!"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/search")
async def search_places(request_data: SearchRequest):
    """
    Searches for locations by name or address. Allows optional filtering by category.
    """
    query = f"%{request_data.query.lower().strip()}%"
    category = request_data.category
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            sql = "SELECT * FROM locations WHERE (LOWER(name) LIKE ? OR LOWER(location_address) LIKE ?)"
            params = [query, query]

            if category != "All":
                sql += " AND category = ?"
                params.append(category)

            cursor.execute(sql, params)
            rows = cursor.fetchall()
            results = [dict(row) for row in rows]
        return {"status": "success", "results": results}
    except Exception as e:
        return {"status": "error", "message": str(e)}


# --- ITINERARIES ---

@app.post("/save_itinerary")
async def save_itinerary(data: dict):
    """
    Saves a user's multi-day trip itinerary into the database.
    Iterates through the provided daily plans and saves each activity.
    """
    try:
        email = data.get('email')
        trip_name = data.get('trip_name')
        destination = data.get('destination')
        plans = data.get('plans', {})

        with get_db_connection() as conn:
            cursor = conn.cursor()
            for day, activities in plans.items():
                for act in activities:
                    cursor.execute('''
                        INSERT INTO itineraries (user_email, trip_name, destination, day, activity, cost)
                        VALUES (?, ?, ?, ?, ?, ?)
                    ''', (email, trip_name, destination, day, act['name'], str(act['cost'])))
            conn.commit()
        return {"status": "success", "message": "Saved to SQLite Database!"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.get("/get_csv_data/{email}")
async def get_csv_data(email: str):
    """
    Retrieves all itinerary data for a user, formatted specifically for CSV export.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM itineraries WHERE user_email=?", (email,))
            rows = cursor.fetchall()

            results = []
            for row in rows:
                results.append({
                    "Email": row["user_email"],
                    "Destination": row["destination"],
                    "trip_name": row["trip_name"],
                    "Day": row["day"],
                    "Activity": row["activity"],
                    "Cost": row["cost"],
                    "start_date": "N/A"
                })
            return results
    except Exception as e:
        print(f"Fetch Error: {e}")
        return []


@app.get("/get_itineraries/{email}")
async def get_itineraries(email: str):
    """
    Retrieves all saved itineraries for a specific user.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM itineraries WHERE user_email=?", (email,))
            rows = cursor.fetchall()
            return [dict(row) for row in rows]
    except Exception as e:
        return []


@app.delete("/delete_itinerary/{id}")
async def delete_itinerary(id: int):
    """
    Deletes a specific itinerary item by its database ID.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("DELETE FROM itineraries WHERE id = ?", (id,))
            conn.commit()
        return {"status": "success", "message": "Deleted successfully"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


# --- FAVOURITES ---

@app.post("/add_favourite")
async def add_favourite(data: dict):
    """
    Adds a specific location to the user's list of favourites.
    Checks to ensure duplicates aren't added.
    """
    try:
        email = data.get('email')
        location_id = data.get('location_id', 0)
        name = data.get('name')
        location = data.get('location')
        category = data.get('category')
        image_url = data.get('image_url')
        description = data.get('description')

        if not email or not name:
            return {"status": "error", "message": "Missing required fields: email and name"}

        with get_db_connection() as conn:
            cursor = conn.cursor()

            # Check for existing favorite
            cursor.execute("SELECT id FROM favourites WHERE user_email=? AND name=?", (email, name))
            existing = cursor.fetchone()

            if existing:
                return {"status": "success", "message": "Already in Favourites!"}

            cursor.execute('''
                INSERT INTO favourites (user_email, location_id, name, location, category, image_url, description)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            ''', (email, location_id, name, location, category, image_url, description))
            conn.commit()
        return {"status": "success", "message": "Added to Favourites!", "is_new": True}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.get("/get_favourites/{email}")
async def get_favourites(email: str):
    """
    Retrieves all favourite locations saved by a specific user.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM favourites WHERE user_email=?", (email,))
            rows = cursor.fetchall()
            return [dict(row) for row in rows]
    except Exception as e:
        return []


@app.get("/check_favourite/{email}/{name}")
async def check_favourite(email: str, name: str):
    """
    Checks if a specific location is already in a user's favourites list.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT id FROM favourites WHERE user_email=? AND name=?", (email, name))
            result = cursor.fetchone()
            if result:
                return {"status": "success", "is_favorite": True, "id": result[0]}
            else:
                return {"status": "success", "is_favorite": False}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.delete("/delete_favourite/{id}")
async def delete_favourite(id: int):
    """
    Removes a location from a user's favourites using the favourite entry's ID.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("DELETE FROM favourites WHERE id = ?", (id,))
            conn.commit()
        return {"status": "success", "message": "Removed from Favourites!"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


# --- EXPENSES ---

@app.post("/add_expense")
async def add_expense(data: dict):
    """
    Adds a new expense entry for a specific user.
    """
    try:
        email = data.get('email')
        title = data.get('title')
        amount = data.get('amount')

        if not email or not title or amount is None:
            return {"status": "error", "message": "Missing required fields"}

        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute('''
                INSERT INTO expenses (email, title, amount)
                VALUES (?, ?, ?)
            ''', (email, title, float(amount)))
            conn.commit()
        return {"status": "success", "message": "Expense added successfully"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.get("/get_expenses/{email}")
async def get_expenses(email: str):
    """
    Retrieves all expenses tracked by a specific user.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM expenses WHERE email=?", (email,))
            rows = cursor.fetchall()
            return [dict(row) for row in rows]
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.delete("/delete_expense/{id}")
async def delete_expense(id: int):
    """
    Deletes a specific expense record by its ID.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("DELETE FROM expenses WHERE id = ?", (id,))
            conn.commit()
        return {"status": "success", "message": "Expense deleted successfully"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


# --- PROFILES ---

@app.post("/update_profile")
async def update_profile(data: UpdateProfileRequest):
    """
    Updates or inserts the user's first and last name into the database.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            # Uses ON CONFLICT to insert if new, or update if it exists
            cursor.execute('''
                INSERT INTO user_names (email, first_name, last_name) 
                VALUES(?, ?, ?) 
                ON CONFLICT(email) DO UPDATE SET first_name=excluded.first_name, last_name=excluded.last_name''',
                           (data.email, data.firstName, data.lastName))
            conn.commit()
        return {"status": "success", "message": "Profile updated in new table!"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.get("/get_user_info/{email}")
async def get_user_info(email: str):
    """
    Retrieves user profile information (first and last name) based on email.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT first_name, last_name FROM user_names WHERE email=?", (email,))
            user = cursor.fetchone()
            if user: return dict(user)
            return {"first_name": "", "last_name": ""}
    except Exception as e:
        return {"error": str(e)}


@app.get("/get_profile")
async def get_profile(email: str):
    """
    Alias for retrieving user profile info, formats keys slightly differently.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT first_name, last_name FROM user_names WHERE email=?", (email,))
            user = cursor.fetchone()
            if user:
                return {"firstName": user[0], "lastName": user[1]}
            return {"firstName": "", "lastName": ""}
    except Exception as e:
        return {"error": str(e)}


# --- AVATAR MANAGEMENT ---

@app.get("/get_all_avatars")
async def get_all_avatars():
    """
    Retrieves the list of all available system avatars that users can choose from.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT id, avatar_name, avatar_link FROM avatars ORDER BY id")
            avatars = cursor.fetchall()
            return [{"id": row[0], "name": row[1], "link": row[2]} for row in avatars]
    except Exception as e:
        return {"error": str(e)}


@app.post("/save_user_avatar")
async def save_user_avatar(data: dict):
    """
    Saves or updates the user's selected avatar choice.
    """
    try:
        email = data.get("email")
        avatar_id = data.get("avatar_id")

        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute('''
                INSERT INTO user_avatars (email, avatar_id) 
                VALUES(?, ?) 
                ON CONFLICT(email) DO UPDATE SET avatar_id=excluded.avatar_id''',
                           (email, avatar_id))
            conn.commit()
        return {"status": "success", "message": "Avatar saved successfully!"}
    except Exception as e:
        return {"status": "error", "message": str(e)}


@app.get("/get_user_avatar")
async def get_user_avatar(email: str):
    """
    Retrieves the currently assigned avatar for a specific user.
    Returns a default empty object if none is set.
    """
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            # JOIN query to fetch actual avatar details using the user_avatars mapping table
            cursor.execute('''
                SELECT a.id, a.avatar_name, a.avatar_link 
                FROM user_avatars ua
                JOIN avatars a ON ua.avatar_id = a.id
                WHERE ua.email = ?''', (email,))
            result = cursor.fetchone()
            if result:
                return {"id": result[0], "name": result[1], "link": result[2]}
            return {"id": None, "name": "Default", "link": ""}
    except Exception as e:
        return {"error": str(e)}


# --- ENTRY POINT ---
if __name__ == "__main__":
    # Start the FastAPI server using Uvicorn
    uvicorn.run(app, host="0.0.0.0", port=5000)