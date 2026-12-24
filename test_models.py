
from config import app, db
from models import MemberProfile, ActivityType, MemberPreference

with app.app_context():

    members = MemberProfile.query.all()
    activities = ActivityType.query.all()
    preferences = MemberPreference.query.all()

    print("\n--- MEMBERS ---")
    for member in members:
        print(member.MemberID, member.Username)

    print("\n--- ACTIVITIES ---")
    for activity in activities:
        print(activity.ActivityID, activity.ActivityName)

    print("\n--- PREFERENCES ---")
    for preference in preferences:
        print(
            preference.member.Username,
            preference.activity.ActivityName
        )

