"""Compile the public result contracts against the actual semantics modules."""

import subprocess
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
CONTRACTS = ROOT / "tests/semantics/ReviewOutputs.lean"


class ReviewOutputTests(unittest.TestCase):
    def test_public_result_contracts(self):
        imports = [
            line.removeprefix("import ")
            for line in CONTRACTS.read_text(encoding="utf-8").splitlines()
            if line.startswith("import CnLaw.")
        ]
        self.assertTrue(imports)
        subprocess.run(["lake", "build", *imports], cwd=ROOT, check=True)
        subprocess.run(["lake", "env", "lean", str(CONTRACTS)], cwd=ROOT, check=True)
