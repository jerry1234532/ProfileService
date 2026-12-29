from flask.views import MethodView
from flask_smorest import Blueprint

from models import ActivityType
from schemas import ActivitySchema

blp = Blueprint(
    "activities",
    "activities",
    url_prefix="/api/activities",
    description="Available activity operations"
)


@blp.route("/")
class ActivityList(MethodView):

    @blp.response(200, ActivitySchema(many=True))
    def get(self):
        """Retrieve all available activities."""
        return ActivityType.query.order_by(
            ActivityType.ActivityName
        ).all()
