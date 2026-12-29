
from config import db


class MemberProfile(db.Model):
    __tablename__ = "MEMBER_PROFILE"
    __table_args__ = {"schema": "CW2"}

    MemberID = db.Column(db.Integer, primary_key=True, autoincrement=True)
    Username = db.Column(db.String(100), unique=True, nullable=False)
    FirstName = db.Column(db.String(50), nullable=False)
    LastName = db.Column(db.String(50), nullable=False)
    AboutMe = db.Column(db.String(500), nullable=True)
    Location = db.Column(db.String(100), nullable=True)
    Height = db.Column(db.Numeric(5, 2), nullable=True)
    Weight = db.Column(db.Numeric(5, 2), nullable=True)
    Birthday = db.Column(db.Date, nullable=True)
    Email = db.Column(db.String(254), nullable=True)
    Units = db.Column(db.String(10), nullable=False)
    ActivityTimePreference = db.Column(db.String(10), nullable=False)

    preferences = db.relationship(
        "MemberPreference",
        back_populates="member",
        cascade="all, delete-orphan"
    )


class ActivityType(db.Model):
    __tablename__ = "ACTIVITY_TYPE"
    __table_args__ = {"schema": "CW2"}

    ActivityID = db.Column(db.Integer, primary_key=True, autoincrement=True)
    ActivityName = db.Column(db.String(100), unique=True, nullable=False)

    preferences = db.relationship(
        "MemberPreference",
        back_populates="activity"
    )


class MemberPreference(db.Model):
    __tablename__ = "MEMBER_PREFERENCE"
    __table_args__ = {"schema": "CW2"}

    MemberID = db.Column(
        db.Integer,
        db.ForeignKey("CW2.MEMBER_PROFILE.MemberID"),
        primary_key=True,
        nullable=False
    )

    ActivityID = db.Column(
        db.Integer,
        db.ForeignKey("CW2.ACTIVITY_TYPE.ActivityID"),
        primary_key=True,
        nullable=False
    )

    member = db.relationship(
        "MemberProfile",
        back_populates="preferences"
    )

    activity = db.relationship(
        "ActivityType",
        back_populates="preferences"
    )

