from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo import MongoClient
from bson import ObjectId
from werkzeug.security import generate_password_hash, check_password_hash
from dotenv import load_dotenv
from functools import wraps
import jwt
import os
from datetime import datetime

load_dotenv()

app = Flask(__name__)
CORS(app)

# --------------------------------------------------
# Configuration
# --------------------------------------------------

MONGO_URI = os.getenv("MONGO_URI")
DATABASE_NAME = os.getenv("DATABASE_NAME", "todo_app")
JWT_SECRET = os.getenv("JWT_SECRET")

if not MONGO_URI:
    raise ValueError("MONGO_URI is missing in .env")

if not JWT_SECRET:
    raise ValueError("JWT_SECRET is missing in .env")


# --------------------------------------------------
# MongoDB
# --------------------------------------------------

client = MongoClient(MONGO_URI)

db = client[DATABASE_NAME]

users_collection = db["users"]
todos_collection = db["todos"]


# --------------------------------------------------
# Helper functions
# --------------------------------------------------

def generate_token(user_id):
    """
    Generate JWT token.

    This token intentionally does not expire so that
    the user remains logged in until they explicitly
    press Logout in the Flutter application.
    """

    payload = {
        "user_id": str(user_id)
    }

    token = jwt.encode(
        payload,
        JWT_SECRET,
        algorithm="HS256"
    )

    return token


def token_required(f):

    @wraps(f)
    def decorated(*args, **kwargs):

        auth_header = request.headers.get("Authorization")

        if not auth_header:
            return jsonify({
                "success": False,
                "message": "Authorization token is required"
            }), 401

        try:

            # Expected:
            # Authorization: Bearer TOKEN

            parts = auth_header.split(" ")

            if len(parts) != 2 or parts[0] != "Bearer":
                return jsonify({
                    "success": False,
                    "message": "Invalid authorization format"
                }), 401

            token = parts[1]

            decoded = jwt.decode(
                token,
                JWT_SECRET,
                algorithms=["HS256"]
            )

            user_id = decoded["user_id"]

            user = users_collection.find_one({
                "_id": ObjectId(user_id)
            })

            if not user:
                return jsonify({
                    "success": False,
                    "message": "User not found"
                }), 401

            request.user = user

        except jwt.InvalidTokenError:
            return jsonify({
                "success": False,
                "message": "Invalid or expired token"
            }), 401

        except Exception:
            return jsonify({
                "success": False,
                "message": "Authentication failed"
            }), 401

        return f(*args, **kwargs)

    return decorated


def serialize_todo(todo):

    return {
        "id": str(todo["_id"]),
        "title": todo["title"],
        "description": todo.get("description", ""),
        "completed": todo.get("completed", False),
        "created_at": todo.get("created_at").isoformat()
        if todo.get("created_at")
        else None
    }


# --------------------------------------------------
# Home
# --------------------------------------------------

@app.route("/", methods=["GET"])
def home():

    return jsonify({
        "success": True,
        "message": "Todo API is running"
    })


# --------------------------------------------------
# SIGNUP
# --------------------------------------------------

@app.route("/api/auth/signup", methods=["POST"])
def signup():

    data = request.get_json()

    if not data:
        return jsonify({
            "success": False,
            "message": "Request body is required"
        }), 400

    name = data.get("name", "").strip()
    email = data.get("email", "").strip().lower()
    password = data.get("password", "")

    if not name:
        return jsonify({
            "success": False,
            "message": "Name is required"
        }), 400

    if not email:
        return jsonify({
            "success": False,
            "message": "Email is required"
        }), 400

    if not password:
        return jsonify({
            "success": False,
            "message": "Password is required"
        }), 400

    if len(password) < 6:
        return jsonify({
            "success": False,
            "message": "Password must contain at least 6 characters"
        }), 400

    existing_user = users_collection.find_one({
        "email": email
    })

    if existing_user:

        return jsonify({
            "success": False,
            "message": "Email already registered"
        }), 409

    hashed_password = generate_password_hash(password)

    user = {
        "name": name,
        "email": email,
        "password": hashed_password,
        "created_at": datetime.utcnow()
    }

    result = users_collection.insert_one(user)

    token = generate_token(result.inserted_id)

    return jsonify({
        "success": True,
        "message": "Account created successfully",
        "token": token,
        "user": {
            "id": str(result.inserted_id),
            "name": name,
            "email": email
        }
    }), 201


# --------------------------------------------------
# LOGIN
# --------------------------------------------------

@app.route("/api/auth/login", methods=["POST"])
def login():

    data = request.get_json()

    if not data:
        return jsonify({
            "success": False,
            "message": "Request body is required"
        }), 400

    email = data.get("email", "").strip().lower()
    password = data.get("password", "")

    if not email or not password:

        return jsonify({
            "success": False,
            "message": "Email and password are required"
        }), 400

    user = users_collection.find_one({
        "email": email
    })

    if not user:

        return jsonify({
            "success": False,
            "message": "Invalid email or password"
        }), 401

    password_valid = check_password_hash(
        user["password"],
        password
    )

    if not password_valid:

        return jsonify({
            "success": False,
            "message": "Invalid email or password"
        }), 401

    token = generate_token(user["_id"])

    return jsonify({
        "success": True,
        "message": "Login successful",
        "token": token,
        "user": {
            "id": str(user["_id"]),
            "name": user["name"],
            "email": user["email"]
        }
    })


# --------------------------------------------------
# GET CURRENT USER
# --------------------------------------------------

@app.route("/api/auth/me", methods=["GET"])
@token_required
def current_user():

    user = request.user

    return jsonify({
        "success": True,
        "user": {
            "id": str(user["_id"]),
            "name": user["name"],
            "email": user["email"]
        }
    })


# --------------------------------------------------
# GET TODOS
# --------------------------------------------------

@app.route("/api/todos", methods=["GET"])
@token_required
def get_todos():

    user_id = request.user["_id"]

    todos = todos_collection.find({
        "user_id": user_id
    }).sort("created_at", -1)

    todo_list = []

    for todo in todos:
        todo_list.append(
            serialize_todo(todo)
        )

    return jsonify({
        "success": True,
        "todos": todo_list
    })


# --------------------------------------------------
# CREATE TODO
# --------------------------------------------------

@app.route("/api/todos", methods=["POST"])
@token_required
def create_todo():

    data = request.get_json()

    if not data:
        return jsonify({
            "success": False,
            "message": "Request body is required"
        }), 400

    title = data.get("title", "").strip()
    description = data.get("description", "").strip()

    if not title:

        return jsonify({
            "success": False,
            "message": "Todo title is required"
        }), 400

    todo = {
        "user_id": request.user["_id"],
        "title": title,
        "description": description,
        "completed": False,
        "created_at": datetime.utcnow()
    }

    result = todos_collection.insert_one(todo)

    created_todo = todos_collection.find_one({
        "_id": result.inserted_id
    })

    return jsonify({
        "success": True,
        "message": "Todo created successfully",
        "todo": serialize_todo(created_todo)
    }), 201


# --------------------------------------------------
# UPDATE TODO
# --------------------------------------------------

@app.route("/api/todos/<todo_id>", methods=["PUT"])
@token_required
def update_todo(todo_id):

    data = request.get_json()

    if not data:

        return jsonify({
            "success": False,
            "message": "Request body is required"
        }), 400

    try:

        object_id = ObjectId(todo_id)

    except Exception:

        return jsonify({
            "success": False,
            "message": "Invalid todo ID"
        }), 400

    todo = todos_collection.find_one({
        "_id": object_id,
        "user_id": request.user["_id"]
    })

    if not todo:

        return jsonify({
            "success": False,
            "message": "Todo not found"
        }), 404

    update_data = {}

    if "title" in data:
        title = data["title"].strip()

        if not title:
            return jsonify({
                "success": False,
                "message": "Todo title cannot be empty"
            }), 400

        update_data["title"] = title

    if "description" in data:
        update_data["description"] = data["description"].strip()

    if "completed" in data:
        update_data["completed"] = bool(data["completed"])

    if update_data:

        todos_collection.update_one(
            {
                "_id": object_id,
                "user_id": request.user["_id"]
            },
            {
                "$set": update_data
            }
        )

    updated_todo = todos_collection.find_one({
        "_id": object_id
    })

    return jsonify({
        "success": True,
        "message": "Todo updated successfully",
        "todo": serialize_todo(updated_todo)
    })


# --------------------------------------------------
# DELETE TODO
# --------------------------------------------------

@app.route("/api/todos/<todo_id>", methods=["DELETE"])
@token_required
def delete_todo(todo_id):

    try:

        object_id = ObjectId(todo_id)

    except Exception:

        return jsonify({
            "success": False,
            "message": "Invalid todo ID"
        }), 400

    result = todos_collection.delete_one({
        "_id": object_id,
        "user_id": request.user["_id"]
    })

    if result.deleted_count == 0:

        return jsonify({
            "success": False,
            "message": "Todo not found"
        }), 404

    return jsonify({
        "success": True,
        "message": "Todo deleted successfully"
    })


# --------------------------------------------------
# RUN SERVER
# --------------------------------------------------

if __name__ == "__main__":

    app.run(
        host="0.0.0.0",
        port=5000,
        debug=True
    )