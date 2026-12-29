
from flask.views import MethodView
from flask_smorest import Blueprint, abort
from sqlalchemy.exc import IntegrityError

from config import db
from models import MemberProfile, ActivityType, MemberPreference
from schemas import ActivitySchema
from marshmallow import Schema, fields


blp = Blueprint(
    "preferences",
    "preferences",
    url_prefix="/api/profiles",
    description="Member activity preference operations"
)


class PreferenceCreateSchema(Schema):
    ActivityID = fields.Integer(required=True)


@blp.route("/<int:member_id>/preferences")
class MemberPreferenceList(MethodView):

    @blp.response(200, ActivitySchema(many=True))
    def get(self, member_id):
        """Retrieve a member's favourite activities."""

        member = db.session.get(MemberProfile, member_id)

        if member is None:
            abort(404, message="Profile not found")

        return [
            preference.activity
            for preference in member.preferences
        ]

    @blp.arguments(PreferenceCreateSchema)
    @blp.response(201, ActivitySchema)
    def post(self, preference_data, member_id):
        """Add an activity to a member's preferences."""

        member = db.session.get(MemberProfile, member_id)

        if member is None:
            abort(404, message="Profile not found")

        activity_id = preference_data["ActivityID"]
        activity = db.session.get(ActivityType, activity_id)

        if activity is None:
            abort(404, message="Activity not found")

        existing = db.session.get(
            MemberPreference,
            (member_id, activity_id)
        )

        if existing:
            abort(409, message="Activity already selected")

        preference = MemberPreference(
            MemberID=member_id,
            ActivityID=activity_id
        )

        db.session.add(preference)

        try:
            db.session.commit()
        except IntegrityError:
            db.session.rollback()
            abort(409, message="Preference already exists")

        return activity


@blp.route("/<int:member_id>/preferences/<int:activity_id>")
class MemberPreferenceDetail(MethodView):

    @blp.response(204)
    def delete(self, member_id, activity_id):
        """Remove an activity from a member's preferences."""

        preference = db.session.get(
            MemberPreference,
            (member_id, activity_id)
        )

        if preference is None:
            abort(404, message="Preference not found")

        db.session.delete(preference)
        db.session.commit()

        return None
