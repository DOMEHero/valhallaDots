#!/usr/bin/env python3

import json
import os
from pathlib import Path

import requests


api_key = "key here"
city = "Saint Petersburg City"


def main():
    key_file = os.environ.get("VALHALLA_WEATHER_KEY_FILE")
    location = os.environ.get("VALHALLA_WEATHER_CITY", city)

    try:
        key = Path(key_file).read_text().strip() if key_file else api_key
        if not key or key == "key here":
            print(json.dumps({"text": ""}))
            return

        response = requests.get(
            "https://api.weatherapi.com/v1/current.json",
            params={"key": key, "q": location, "aqi": "no"},
            timeout=5,
        )
        response.raise_for_status()
        temperature = response.json()["current"]["temp_c"]
        print(json.dumps({"text": f" {temperature}°C "}))
    except (OSError, requests.RequestException, ValueError, KeyError):
        print(json.dumps({"text": ""}))


if __name__ == "__main__":
    main()
