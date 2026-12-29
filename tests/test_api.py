import uuid

from app import app


def test_home():
    client = app.test_client()

    response = client.get("/")

    assert response.status_code == 200


def test_get_activities():
    client = app.test_client()

    response = client.get("/api/activities/")

    assert response.status_code == 200
    assert isinstance(response.json, list)


def test_profile_crud():
    client = app.test_client()

    username = f"pytest_{uuid.uuid4().hex[:12]}"

    profile_data = {
        "Username": username,
        "FirstName": "Test",
        "LastName": "User",
        "AboutMe": "Created by an automated test",
        "Location": "Plymouth",
        "Height": None,
        "Weight": None,
        "Birthday": None,
        "Units": "Metric",
        "ActivityTimePreference": "Pace"
    }

    # Create a profile
    response = client.post(
        "/api/profiles/",
        json=profile_data
    )

    assert response.status_code == 201

    member_id = response.json["MemberID"]

    try:
        # Retrieve the profile
        response = client.get(
            f"/api/profiles/{member_id}"
        )

        assert response.status_code == 200
        assert response.json["Username"] == username

        # Update the profile
        updated_data = {
            **profile_data,
            "FirstName": "Updated"
        }

        response = client.put(
            f"/api/profiles/{member_id}",
            json=updated_data
        )

        assert response.status_code == 200
        assert response.json["FirstName"] == "Updated"

    finally:
        # Remove the test profile
        response = client.delete(
            f"/api/profiles/{member_id}"
        )

        assert response.status_code == 204
