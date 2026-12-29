
import requests

from flask.views import MethodView
from flask_smorest import Blueprint, abort
from marshmallow import Schema, fields, validate

from config import db
from models import MemberProfile


AUTH_URL = (
    "https://web.socem.plymouth.ac.uk/"
    "COMP2001/auth/api/users"
)

blp = Blueprint(
    "authentication",
    "authentication",
    url_prefix="/api/auth",
    description="University account authentication"
)


class LoginSchema(Schema):
    email = fields.Email(required=True)
    password = fields.String(
        required=True,
        validate=validate.Length(min=1)
    )


class LoginResponseSchema(Schema):
    status = fields.String()
    message = fields.String()
    MemberID = fields.Integer()
    Username = fields.String()


@blp.route("/login")
class Login(MethodView):

    @blp.arguments(LoginSchema)
    @blp.response(200, LoginResponseSchema)
    def post(self, login_data):
        """Authenticate a user using the University Authenticator."""

        try:
            response = requests.post(
                AUTH_URL,
                json={
                    "email": login_data["email"],
                    "password": login_data["password"]
                },
                timeout=10
            )

        except requests.exceptions.Timeout:
            abort(504, message="Authenticator request timed out")

        except requests.exceptions.RequestException:
            abort(502, message="Could not contact University Authenticator")

        if response.status_code != 200:
            abort(401, message="Invalid login credentials")

        try:
            auth_result = response.json()
        except ValueError:
            abort(502, message="Invalid response from University Authenticator")

        # The successful response previously observed was:
        # ["Verified", "True"]
        if not (
            isinstance(auth_result, list)
            and len(auth_result) >= 2
            and str(auth_result[0]).lower() == "verified"
            and str(auth_result[1]).lower() == "true"
        ):
            abort(401, message="Authentication failed")

        # Find the ProfileService profile associated with this email.
        profile = MemberProfile.query.filter_by(
            Email=login_data["email"]
        ).first()

        if profile is None:
            abort(
                404,
                message="Authenticated account has no registered profile"
            )

        return {
            "status": "success",
            "message": "Authentication successful",
            "MemberID": profile.MemberID,
            "Username": profile.Username
        }
