# MoodCloud

MoodCloud is a SwiftUI app for logging mood, stress and energy, getting personalized suggestions and reviewing trends. The iOS client uses the FastAPI server in [MoodCloud/MoodCloudBackend](MoodCloud/MoodCloudBackend). The separate [backend/main.py](backend/main.py) runs an interactive command-line program.

## Start a local API with an empty database

Use Python 3.12 and a macOS or Linux shell. From the repository root, copy only the Python source into a temporary directory. The API creates SQLite storage beside `database.py`, so running this copy keeps test check-ins out of the database tracked by Git.

```sh
run_dir="$(mktemp -d)" &&
  cp MoodCloud/MoodCloudBackend/*.py "$run_dir/" &&
  cd "$run_dir" &&
  python3 -m venv .venv &&
  .venv/bin/python -m pip install fastapi==0.168.3 uvicorn==0.58.0 &&
  .venv/bin/python -m uvicorn api:app --host 127.0.0.1 --port 8000
```

Leave this terminal running. Use synthetic data only. Ctrl+C stops the server but leaves the temporary database on disk. Repeat the setup from the repository root for a clean database or to pick up source changes.

## Check the API

Run these commands in a second terminal.

```sh
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/checkin \
  -H 'Content-Type: application/json' \
  -d '{"mood":"calm","stress_level":2,"energy_level":4}'
curl -fsS http://127.0.0.1:8000/dashboard
```

Look for `"status":"ok"`, then a saved `mood_entry` with mood `calm` and a nonempty `suggestions` list. The dashboard should return JSON. Explore the other endpoints at [Swagger UI](http://127.0.0.1:8000/docs).

## Run the iOS app

On macOS, open `MoodCloud.xcodeproj` in Xcode, select the MoodCloud scheme and an iPhone simulator running iOS 26.5 or later, then press Command-R. Try a check-in and look for suggestions.

[MoodCloudAPI.swift](MoodCloud/Services/MoodCloudAPI.swift) connects to `http://127.0.0.1:8000`. Run the API on the same Mac as the simulator. On a physical iPhone, this address points to the phone itself.
