
from flask import jsonify
from sqlalchemy import text
from flask_smorest import Api

from config import app, db
from profiles import blp as profiles_blueprint
from activities import blp as activities_blueprint
from preferences import blp as preferences_blueprint
from auth import blp as auth_blueprint

# API configuration
app.config["API_TITLE"] = "ProfileService API"
app.config["API_VERSION"] = "v1"
app.config["OPENAPI_VERSION"] = "3.0.3"

app.config["OPENAPI_URL_PREFIX"] = "/"
app.config["OPENAPI_SWAGGER_UI_PATH"] = "/swagger-ui"
app.config["OPENAPI_SWAGGER_UI_URL"] = (
    "https://cdn.jsdelivr.net/npm/swagger-ui-dist/"
)


api = Api(app)
api.register_blueprint(profiles_blueprint)
api.register_blueprint(activities_blueprint)
api.register_blueprint(preferences_blueprint)
api.register_blueprint(auth_blueprint)

# Home route
@app.route("/")
def home():
    return """
    <h1>ProfileService</h1>
    <p>Welcome to the ProfileService API!</p>
    <p>Your Flask application is running.</p>
    """


# Application health check
@app.route("/api/health")
def health():
    return jsonify({
        "status": "success",
        "message": "ProfileService is running"
    }), 200


# Database health check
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


# Start application
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=True)
