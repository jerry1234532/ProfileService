
import os
import requests
from dotenv import load_dotenv

load_dotenv()

auth_url = "https://web.socem.plymouth.ac.uk/COMP2001/auth/api/users"

email = os.getenv("AUTH_EMAIL")
password = os.getenv("AUTH_PASSWORD")

credentials = {
    "email": email,
    "password": password
}

try:
    response = requests.post(
        auth_url,
        json=credentials,
        timeout=15
    )

    if response.status_code == 200:
        try:
            json_response = response.json()
            print("Authenticated successfully:")
            print(json_response)
        except requests.exceptions.JSONDecodeError:
            print("Response was not valid JSON:")
            print(response.text)
    else:
        print("Authentication failed:", response.status_code)
        print(response.text)

except requests.exceptions.RequestException as error:
    print("Could not contact authenticator:")
    print(error)
