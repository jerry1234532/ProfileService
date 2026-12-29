
from marshmallow import Schema, fields, validate


class ProfileCreateSchema(Schema):
    Username = fields.String(
        required=True,
        validate=validate.Length(max=100)
    )
    FirstName = fields.String(
        required=True,
        validate=validate.Length(max=50)
    )
    LastName = fields.String(
        required=True,
        validate=validate.Length(max=50)
    )
    Email = fields.Email(
        allow_none=True,
        validate=validate.Length(max=254)
    )
    AboutMe = fields.String(
        allow_none=True,
        validate=validate.Length(max=500)
    )
    Location = fields.String(
        allow_none=True,
        validate=validate.Length(max=100)
    )
    Height = fields.Decimal(allow_none=True, as_string=True)
    Weight = fields.Decimal(allow_none=True, as_string=True)
    Birthday = fields.Date(allow_none=True)
    Units = fields.String(
        required=True,
        validate=validate.OneOf(["Imperial", "Metric"])
    )
    ActivityTimePreference = fields.String(
        required=True,
        validate=validate.OneOf(["Speed", "Pace"])
    )


class ProfileSchema(Schema):
    MemberID = fields.Integer(dump_only=True)
    Username = fields.String()
    FirstName = fields.String()
    LastName = fields.String()
    Email = fields.Email(allow_none=True)
    AboutMe = fields.String(allow_none=True)
    Location = fields.String(allow_none=True)
    Height = fields.Decimal(allow_none=True, as_string=True)
    Weight = fields.Decimal(allow_none=True, as_string=True)
    Birthday = fields.Date(allow_none=True)
    Units = fields.String()
    ActivityTimePreference = fields.String()


class ActivitySchema(Schema):
    ActivityID = fields.Integer(dump_only=True)
    ActivityName = fields.String()
