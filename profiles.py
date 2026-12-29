
from flask.views import MethodView
from flask_smorest import Blueprint, abort
from sqlalchemy.exc import IntegrityError

from config import db
from models import MemberProfile
from schemas import ProfileSchema, ProfileCreateSchema

blp = Blueprint(
    "profiles",
    "profiles",
    url_prefix="/api/profiles",
    description="Member profile operations"
)


@blp.route("/")
class ProfileList(MethodView):

    @blp.response(200, ProfileSchema(many=True))
    def get(self):
        """Retrieve all member profiles."""
        return MemberProfile.query.order_by(
            MemberProfile.MemberID
        ).all()

    @blp.arguments(ProfileCreateSchema)
    @blp.response(201, ProfileSchema)
    def post(self, profile_data):
        """Create a member profile."""
        profile = MemberProfile(**profile_data)
        db.session.add(profile)

        try:
            db.session.commit()
        except IntegrityError:
            db.session.rollback()
            abort(
                409,
                message="Username or email address already exists"
            )

        return profile


@blp.route("/<int:member_id>")
class ProfileDetail(MethodView):

    @blp.response(200, ProfileSchema)
    def get(self, member_id):
        """Retrieve one member profile."""
        profile = db.session.get(MemberProfile, member_id)

        if profile is None:
            abort(404, message="Profile not found")

        return profile

    @blp.arguments(ProfileCreateSchema)
    @blp.response(200, ProfileSchema)
    def put(self, profile_data, member_id):
        """Update an existing member profile."""
        profile = db.session.get(MemberProfile, member_id)

        if profile is None:
            abort(404, message="Profile not found")

        for field, value in profile_data.items():
            setattr(profile, field, value)

        try:
            db.session.commit()
        except IntegrityError:
            db.session.rollback()
            abort(
                409,
                message="Username or email address already exists"
            )

        return profile

    @blp.response(204)
    def delete(self, member_id):
        """Delete a member profile."""
        profile = db.session.get(MemberProfile, member_id)

        if profile is None:
            abort(404, message="Profile not found")

        db.session.delete(profile)
        db.session.commit()
        return None

