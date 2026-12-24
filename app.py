from flask import jsonify
from sqlalchemy import text

from config import app, db


@app.route("/")
def home():
    return """
    <h1>ProfileService</h1>
    <p>Welcome to the ProfileService API!</p>
    <p>Your Flask application is running.</p>
    """


@app.route("/api/health")
def health():
    return jsonify({
        "status": "success",
        "message": "ProfileService is running"
    }), 200


@app.route("/api/health/database")
def database_health():
    try:
        result = db.session.execute(text("SELECT @@VERSION"))
        version = result.scalar()

        return jsonify({
            "status": "success",
            "database": "Connected to SQL Server",
            "version": version
        }), 200

    except Exception:
        app.logger.exception("Database connection failed")
        db.session.rollback()

        return jsonify({
            "status": "error",
            "database": "Connection failed"
        }), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=True)
