"""Run against a disposable API copy with python -m unittest discover -s tests."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


class ApiIdTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        folder = tempfile.TemporaryDirectory()
        cls.addClassCleanup(folder.cleanup)
        source = Path(__file__).resolve().parents[1] / "MoodCloud" / "MoodCloudBackend"
        for path in source.glob("*.py"):
            shutil.copy(path, folder.name)

        # Bind in the child so the OS picks an unused port for this test only.
        server = subprocess.Popen(
            [sys.executable, "-c", """
import socket
import uvicorn
sock = socket.socket()
sock.bind(("127.0.0.1", 0))
print(sock.getsockname()[1], flush=True)
uvicorn.Server(uvicorn.Config("api:app", log_level="warning")).run(sockets=[sock])
"""],
            cwd=folder.name, stdout=subprocess.PIPE, text=True,
        )
        cls.addClassCleanup(server.stdout.close)
        cls.addClassCleanup(server.wait, timeout=5)
        cls.addClassCleanup(server.terminate)
        cls.url = f"http://127.0.0.1:{int(server.stdout.readline())}"
        for _ in range(100):
            try:
                with urlopen(cls.url + "/health", timeout=2):
                    return
            except URLError:
                if server.poll() is not None:
                    break
                time.sleep(0.05)
        raise RuntimeError("Test API did not start")

    def test_sqlite_id_boundary(self):
        for value, status in [(2**63 - 1, 404), (2**63, 422), (-2**63 - 1, 422)]:
            for path, body in [
                (f"/moods/{value}", None),
                ("/feedback", json.dumps({"intervention_log_id": value}).encode()),
            ]:
                with self.subTest(path=path, value=value):
                    request = Request(self.url + path, data=body,
                                      headers={"Content-Type": "application/json"})
                    with self.assertRaises(HTTPError) as error:
                        urlopen(request, timeout=2)
                    self.assertEqual(error.exception.code, status)
                    error.exception.close()

    def test_generated_ids_work(self):
        def call(path, body=None):
            data = json.dumps(body).encode() if body is not None else None
            request = Request(self.url + path, data=data,
                              headers={"Content-Type": "application/json"})
            with urlopen(request, timeout=2) as response:
                return json.load(response)

        checkin = call("/checkin", {"mood": "calm", "stress_level": 2, "energy_level": 4})
        entry = call(f"/moods/{checkin['mood_entry_id']}")
        self.assertEqual(entry["mood"], "calm")
        log_id = checkin["suggestions"][0]["intervention_log_id"]
        feedback = call("/feedback", {"intervention_log_id": log_id, "helpful": True})
        self.assertTrue(feedback["intervention_log"]["helpful"])
