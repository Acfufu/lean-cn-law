"""Compile independent evidence-boundary examples against their production imports."""
from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
TOPICS = ("Residents", "Fisheries", "Tourism", "FarmerBurden", "Relic", "Donation")


class EvidenceBoundaryTests(unittest.TestCase):
    def test_separate_topics(self):
        for topic in TOPICS:
            with self.subTest(topic=topic):
                path = Path("tests/semantics") / f"{topic}Evidence.lean"
                lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
                imports = [line.removeprefix("import ") for line in lines
                           if line.startswith("import CnLaw.Semantics.")]
                self.assertTrue(imports)
                subprocess.run(["lake", "build", *imports], cwd=ROOT, check=True)
                subprocess.run(["lake", "env", "lean", str(path)], cwd=ROOT, check=True)
