
# ProfileService API

## Overview

ProfileService is a Flask-based REST API developed for managing member profiles and activity preferences.

The service uses Python, Flask, SQLAlchemy and Microsoft SQL Server.

## Features

- Create a member profile.
- Retrieve all member profiles.
- Retrieve an individual member profile.
- Update an existing member profile.
- Delete a member profile.
- Retrieve available activity types.
- Retrieve a member's activity preferences.
- Add an activity preference to a member.
- Remove an activity preference from a member.

## Technologies

- Python
- Flask
- Flask-Smorest
- SQLAlchemy
- Marshmallow
- Microsoft SQL Server
- ODBC Driver 18
- Docker

## Project Structure

```text
ProfileService/
├── app.py
├── config.py
├── models.py
├── schemas.py
├── profiles.py
├── activities.py
├── preferences.py
├── database.sql
├── requirements.txt
├── Dockerfile
├── .dockerignore
├── .gitignore
└── tests/
```

## Installation

Clone the repository and enter the project directory.

Create and activate a virtual environment:

```bash
python3 -m venv venv
source venv/bin/activate
```

Install the dependencies:

```bash
pip install -r requirements.txt
```

## Database Configuration

Create a `.env` file in the project root containing:

```text
DB_USERNAME=your_username
DB_PASSWORD=your_password
DB_HOST=your_sql_server_host
DB_NAME=your_database_name
```

Do not commit the `.env` file to GitHub.

Run `database.sql` against your SQL Server database to create the CW2 schema and tables.

## Running the API

Start the application:

```bash
python app.py
```

The API will run on:

```text
http://127.0.0.1:8000
```

## API Documentation

Swagger UI is available at:

```text
http://127.0.0.1:8000/swagger-ui
```

## Running Tests

Run the automated tests using:

```bash
pytest
```

## Docker

Build the Docker image:

```bash
docker build -t profileservice .
```

Run the container:

```bash
docker run --env-file .env -p 8000:8000 profileservice
```

The database must be reachable from the container.

## Author

Jared Fice

## Coursework

COMP2001 – Information Management and Retrieval

University of Plymouth
