from flask import Flask, request, jsonify, render_template
import os, json
from datetime import datetime

app = Flask(__name__)
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "data")
DATA_FILE = os.path.join(DATA_DIR, "students.json")

os.makedirs(DATA_DIR, exist_ok=True)
if not os.path.exists(DATA_FILE):
    with open(DATA_FILE, "w", encoding="utf-8") as f:
        json.dump([], f)

def read_students():
    try:
        with open(DATA_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return []

def write_students(data):
    with open(DATA_FILE, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "timestamp": datetime.utcnow().isoformat()})

@app.route("/api/students", methods=["GET", "POST"])
def handle_students():
    if request.method == "GET":
        return jsonify(read_students())
    incoming = request.get_json(silent=True) or {}
    if not incoming.get("id"):
        return jsonify({"error": "Invalid student record"}), 400
    students = read_students()
    sid = str(incoming["id"]).upper()
    updated = False
    for i, s in enumerate(students):
        if str(s.get("id", "")).upper() == sid:
            students[i] = incoming
            updated = True
            break
    if not updated:
        students.append(incoming)
    write_students(students)
    return jsonify(incoming), 201

@app.route("/api/students/<sid>", methods=["PUT", "DELETE"])
def modify_student(sid):
    sid_up = sid.upper()
    students = read_students()
    if request.method == "PUT":
        incoming = request.get_json(silent=True) or {}
        found = False
        for i, s in enumerate(students):
            if str(s.get("id", "")).upper() == sid_up:
                students[i] = {**s, **incoming}
                found = True
                break
        if not found:
            students.append(incoming)
        write_students(students)
        return jsonify(incoming)
    students = [s for s in students if str(s.get("id", "")).upper() != sid_up]
    write_students(students)
    return jsonify({"deleted": sid_up})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
