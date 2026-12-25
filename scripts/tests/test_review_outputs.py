"""Compile the public result contracts against the actual semantics modules."""

import json
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
CONTRACTS = ROOT / "tests/semantics/ReviewOutputs.lean"


sys.path.insert(0, str(ROOT / "scripts"))
from semantic_mutation_check import direct_imports, mask_lean_source  # noqa: E402


IMPORT_RE = re.compile(
    r"^\s*(?:(?:public|private)\s+)?(?:meta\s+)?import\s+(CnLaw\.[A-Za-z0-9_.]+)\s*$"
)


def parse_cnlaw_imports(text: str) -> list[str]:
    """Read the contract's one-line imports after masking Lean comments and literals."""
    masked = mask_lean_source(text, referent_docs={})
    return [m.group(1) for line in masked.splitlines() if (m := IMPORT_RE.match(line))]


def semantic_import_gaps(source: str, index: dict) -> tuple[list[str], list[str]]:
    """Compare explicit constant uses in Lean's .ilean index with mutation discovery."""
    prefix = "CnLaw.Semantics."
    imported = {name for name, *_ in index["directImports"] if name.startswith(prefix)}
    used = set()
    for encoded, record in index["references"].items():
        # Lean encodes each reference key as JSON. A declaration's namespace
        # need not coincide with its defining module.
        constant = json.loads(encoded).get("c")
        if constant is not None and record["usages"] and constant["m"].startswith(prefix):
            used.add(constant["m"])
    if not used:
        raise ValueError("ReviewOutputs.lean has no indexed CnLaw.Semantics references")
    visible = imported & direct_imports(source)
    return sorted(used - visible), sorted(imported - used)


class ReviewOutputTests(unittest.TestCase):
    def test_import_parser_handles_lean_import_variants(self):
        text = "import CnLaw.A -- trailing comment\n  public import CnLaw.B.C\nprivate import Other.D\n-- import CnLaw.No\n"
        self.assertEqual(parse_cnlaw_imports(text), ["CnLaw.A", "CnLaw.B.C"])

    def test_import_parser_masks_nested_comments_and_literals(self):
        text = (
            "/- outer\n/- nested -/\nimport CnLaw.NoSuchModule\n-/\n"
            "import CnLaw.A /- harmless -/\n"
            "public /- interleaved -/ meta import CnLaw.B\n"
            'def s := "not a /- comment\nimport CnLaw.Hidden\n"\n'
            'def raw := r#"quoted "\nimport CnLaw.Fake\n"#\n'
        )
        self.assertEqual(parse_cnlaw_imports(text), ["CnLaw.A", "CnLaw.B"])

    def test_contract_imports_survive_comment_edits(self):
        original = CONTRACTS.read_text(encoding="utf-8")
        expected = parse_cnlaw_imports(original)
        self.assertTrue(expected)
        prefix = "/- outer /- nested -/\nimport CnLaw.NoSuchReviewContractModule\n-/\n"
        self.assertEqual(parse_cnlaw_imports(prefix + original), expected)
        annotated = original.replace(expected[0], expected[0] + " /- harmless -/", 1)
        self.assertNotEqual(annotated, original)
        self.assertEqual(parse_cnlaw_imports(annotated), expected)

    def test_transitive_reference_and_unused_import(self):
        target = "CnLaw.Semantics.CivilCommercial.ConsumerProtection.Defect"
        wrapper = "CnLaw.Semantics.CivilCommercial.ConsumerProtection.AdministrativeReturn"
        key = json.dumps({"c": {"m": target, "n": "CnLaw.Semantics.ConsumerDefect.allocate"}})
        index = {
            "directImports": [[wrapper, False, False, False]],
            "references": {key: {"usages": [[5, 0, 5, 8, "_example"]]}},
        }
        source = f"import {wrapper}\n-- import {target}\n"
        self.assertEqual(semantic_import_gaps(source, index), ([target], [wrapper]))
        index["directImports"] = [[target, False, False, False]]
        self.assertEqual(semantic_import_gaps(f"import {target}\n", index), ([], []))
        self.assertEqual(semantic_import_gaps(f"-- import {target}\n", index), ([target], []))

    def test_empty_reference_index_is_not_a_pass(self):
        with self.assertRaisesRegex(ValueError, "no indexed"):
            semantic_import_gaps("", {"directImports": [], "references": {}})

    def test_public_result_contracts(self):
        source = CONTRACTS.read_text(encoding="utf-8")
        imports = parse_cnlaw_imports(source)
        self.assertTrue(imports)
        subprocess.run(["lake", "build", *imports], cwd=ROOT, check=True)
        with tempfile.TemporaryDirectory() as tmp:
            output = Path(tmp) / "ReviewOutputs.ilean"
            subprocess.run(["lake", "env", "lean", "-i", str(output), str(CONTRACTS)],
                           cwd=ROOT, check=True)
            index = json.loads(output.read_text(encoding="utf-8"))
        missing, unused = semantic_import_gaps(source, index)
        self.assertFalse(missing or unused,
                         f"ReviewOutputs.lean: missing direct imports {missing}, unused imports {unused}")
