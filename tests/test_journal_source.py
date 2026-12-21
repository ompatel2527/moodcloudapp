"""Run with python -m unittest discover -s tests in the API environment."""

from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


class JournalSourceTests(unittest.TestCase):
    def test_partial_feedback(self):
        # Importing api initializes SQLite next to the source. Run in a disposable copy.
        source = Path(__file__).resolve().parents[1] / "MoodCloud" / "MoodCloudBackend"
        with tempfile.TemporaryDirectory() as folder:
            for path in source.glob("*.py"):
                shutil.copy(path, folder)
            script = shutil.copy(__file__, folder)
            subprocess.run([sys.executable, script, "--fixture"], cwd=folder, check=True)


if __name__ == "__main__" and sys.argv[1:] == ["--fixture"]:
    class FeedbackFlow(unittest.TestCase):
        def test_source(self):
            from api import CheckInRequest, FeedbackRequest, create_checkin, journal_entries, submit_feedback

            entry = create_checkin(CheckInRequest(
                mood="calm", stress_level=2, energy_level=4, note="test"
            ))
            log_id = entry["suggestions"][0]["intervention_log_id"]

            def update(**fields):
                submit_feedback(FeedbackRequest(intervention_log_id=log_id, **fields))
                return journal_entries(limit=1)["entries"][0]["copied_from_optional_note"]

            self.assertTrue(update(journal_prompt_text="test", copied_from_optional_note=True))
            self.assertTrue(update(helpful=True))
            self.assertFalse(update(copied_from_optional_note=False))
            self.assertTrue(update(copied_from_optional_note=True))
            self.assertFalse(update(journal_prompt_text="replacement"))

    unittest.main(argv=[sys.argv[0]], defaultTest="FeedbackFlow")
