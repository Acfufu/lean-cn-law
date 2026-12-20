"""Run the Article 541 boundary examples against the production bridge."""

import subprocess
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]


class CreditorRevocationDeadlineTests(unittest.TestCase):
    def test_one_year_deadline_and_following_day(self):
        subprocess.run(
            ["lake", "build", "CnLaw.Semantics.Shared.StatutoryTimePeriodBridge"],
            cwd=ROOT, check=True,
        )
        subprocess.run(
            ["lake", "env", "lean", "tests/semantics/CreditorRevocationDeadline.lean"],
            cwd=ROOT, check=True,
        )
