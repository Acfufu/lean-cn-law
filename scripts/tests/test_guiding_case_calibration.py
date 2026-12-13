import json
import os
import pathlib
import re
import shutil
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import verify  # noqa: E402

REPLAYS_JSON = ROOT / "results" / "guiding_case_calibration" / "replays.json"
CALIBRATION_FILES = [
    ROOT / "scripts" / "judgments" / "guiding_cases_civil_commercial_calibration.lean",
    ROOT / "scripts" / "judgments" / "guiding_cases_labor_social_calibration.lean",
    ROOT / "scripts" / "judgments" / "guiding_cases_admin_criminal_calibration.lean",
]
DOC_ZH = ROOT / "docs" / "guiding-case-calibration.md"
DOC_EN = ROOT / "docs" / "en" / "guiding-case-calibration.md"
REPORT_MD = ROOT / "reports" / "guiding_case_calibration.md"

VALID_OUTCOMES = {
    "model_confirmed",
    "scope_refined",
    "discretion_boundary_confirmed",
    "statutory_tension_evidenced",
}
VALID_DOMAINS = {
    "civil_commercial",
    "labor_social",
    "administrative",
    "criminal_procedural",
}
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
EXCLUDED_PREEXISTING_CASES = {18, 183}


def _lean_olean_ready() -> bool:
    """Return True only when a Lean runner and all required prebuilt CnLaw .olean files exist."""
    if not REPLAYS_JSON.is_file():
        return False
    data = json.loads(REPLAYS_JSON.read_text(encoding="utf-8"))
    lean_lib = ROOT / ".lake" / "build" / "lib" / "lean"
    for entry in data.get("replays", []):
        for mod_rel in entry.get("lean_semantics_modules", []):
            olean = lean_lib / pathlib.Path(mod_rel).with_suffix(".olean")
            if not olean.is_file():
                return False
    if os.name == "nt":
        return shutil.which("wsl") is not None
    return shutil.which("lake") is not None or (pathlib.Path.home() / ".elan" / "bin" / "lake").exists()


class GuidingCaseCalibrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.data = json.loads(REPLAYS_JSON.read_text(encoding="utf-8"))
        cls.replays = cls.data["replays"]

    def test_registry_schema_and_counts_consistent(self) -> None:
        self.assertGreaterEqual(len(self.replays), 12)
        summary = self.data["summary"]
        self.assertEqual(summary["total_cases"], len(self.replays))
        self.assertEqual(summary["total_replay_files"], len(CALIBRATION_FILES))

        case_numbers = [entry["case_number"] for entry in self.replays]
        self.assertEqual(len(case_numbers), len(set(case_numbers)), "Duplicate SPC Guiding Case numbers")
        self.assertTrue(
            EXCLUDED_PREEXISTING_CASES.isdisjoint(case_numbers),
            "Must not duplicate Guiding Cases #18 or #183 already in guiding_cases_labor_and_time_effect.lean",
        )

        outcome_counts: dict[str, int] = {k: 0 for k in VALID_OUTCOMES}
        domain_counts: dict[str, int] = {k: 0 for k in VALID_DOMAINS}
        semantics_modules: set[str] = set()
        total_theorems = 0

        for entry in self.replays:
            for field in (
                "case_number",
                "case_id",
                "title_zh",
                "title_en",
                "official_batch",
                "docket_number",
                "judgment_date",
                "domain",
                "subdomain",
                "linked_statutes",
                "lean_semantics_modules",
                "replay_file",
                "calibration_outcome",
                "lean_theorems",
                "calibration_summary_zh",
                "calibration_summary_en",
                "open_texture_or_false_positive_guard",
            ):
                self.assertIn(field, entry, f"Missing field {field} in case {entry.get('case_number')}")
                self.assertTrue(entry[field], f"Empty field {field} in case {entry.get('case_number')}")

            self.assertIn(entry["calibration_outcome"], VALID_OUTCOMES)
            self.assertIn(entry["domain"], VALID_DOMAINS)
            outcome_counts[entry["calibration_outcome"]] += 1
            domain_counts[entry["domain"]] += 1
            total_theorems += len(entry["lean_theorems"])

            replay_path = ROOT / entry["replay_file"]
            self.assertTrue(replay_path.is_file(), f"Missing replay file: {entry['replay_file']}")
            self.assertIn(replay_path, CALIBRATION_FILES)

            for mod_rel in entry["lean_semantics_modules"]:
                mod_path = ROOT / mod_rel
                self.assertTrue(mod_path.is_file(), f"Linked CnLaw/Semantics module missing: {mod_rel}")
                self.assertTrue(mod_rel.startswith("CnLaw/Semantics/"))
                semantics_modules.add(mod_rel)

        self.assertEqual(summary["outcomes"], outcome_counts)
        self.assertEqual(summary["domains"], domain_counts)
        self.assertEqual(summary["distinct_semantics_modules"], len(semantics_modules))
        self.assertEqual(summary["total_lean_theorems"], total_theorems)
        # Ensure all 4 domains and all 4 calibration outcome types are genuinely exercised.
        for dom, cnt in domain_counts.items():
            self.assertGreater(cnt, 0, f"Domain {dom} must have at least 1 replayed case")
        for out, cnt in outcome_counts.items():
            self.assertGreater(cnt, 0, f"Outcome {out} must have at least 1 replayed case")

    def test_theorems_biject_with_lean_files_and_no_forbidden_constructs(self) -> None:
        # Enforce zero sorry / admit / native_decide / custom axiom across all calibration files.
        verify.check_no_sorry_or_custom_axiom(CALIBRATION_FILES)

        json_theorems_by_file: dict[pathlib.Path, list[str]] = {p: [] for p in CALIBRATION_FILES}
        for entry in self.replays:
            json_theorems_by_file[ROOT / entry["replay_file"]].extend(entry["lean_theorems"])

        for path in CALIBRATION_FILES:
            raw = path.read_text(encoding="utf-8")
            cleaned = verify.strip_lean_comments_and_strings(raw)

            # No module-level maxRecDepth overrides.
            self.assertNotRegex(cleaned, r"\bset_option\s+maxRecDepth\b", f"maxRecDepth forbidden in {path.name}")
            # Must not declare public theorems inside scripts/judgments/*.lean (verify.py invariant).
            self.assertNotRegex(cleaned, r"(?m)^theorem\s+", f"Public theorem forbidden in replay file {path.name}")
            # Must expose an executable main entrypoint for `lake env lean --run`.
            self.assertRegex(cleaned, r"(?m)^def\s+main\s*:\s*IO\b", f"Missing def main in {path.name}")

            # Every referenced CnLaw/Semantics module for cases in this file must actually be imported.
            imported_mods = set(re.findall(r"(?m)^import\s+([\w.]+)", cleaned))
            for entry in self.replays:
                if ROOT / entry["replay_file"] == path:
                    for mod_rel in entry["lean_semantics_modules"]:
                        mod_name = mod_rel.removesuffix(".lean").replace("/", ".")
                        self.assertIn(mod_name, imported_mods, f"{path.name} must import {mod_name}")

            # Exact 1-to-1 bijection between `private theorem` declarations and replays.json.
            lean_theorems = re.findall(r"(?m)^private\s+theorem\s+([A-Za-z0-9_]+)", cleaned)
            self.assertEqual(
                len(lean_theorems),
                len(set(lean_theorems)),
                f"Duplicate private theorem names in {path.name}",
            )
            self.assertEqual(
                set(lean_theorems),
                set(json_theorems_by_file[path]),
                f"Theorem mismatch between {path.name} and replays.json",
            )

    def test_utf8_no_bom_lf_and_docs_report_consistency(self) -> None:
        all_files = [*CALIBRATION_FILES, REPLAYS_JSON, DOC_ZH, DOC_EN, REPORT_MD]
        for path in all_files:
            self.assertTrue(path.is_file(), f"Expected artifact missing: {path}")
            raw_bytes = path.read_bytes()
            self.assertFalse(raw_bytes.startswith(b"\xef\xbb\xbf"), f"UTF-8 BOM found in {path.name}")
            self.assertNotIn(b"\r\n", raw_bytes, f"CRLF line endings found in {path.name}")
            raw_bytes.decode("utf-8")

        report_text = REPORT_MD.read_text(encoding="utf-8")
        doc_zh_text = DOC_ZH.read_text(encoding="utf-8")
        doc_en_text = DOC_EN.read_text(encoding="utf-8")

        # Every case number must appear in the report and both bilingual guides.
        for entry in self.replays:
            num = str(entry["case_number"])
            self.assertIn(f"第 {num} 号", report_text, f"Case #{num} missing from Chinese report")
            self.assertIn(f"#{num}", doc_en_text, f"Case #{num} missing from English guide")
            self.assertIn(f"第 {num} 号", doc_zh_text, f"Case #{num} missing from Chinese guide")

    @unittest.skipUnless(
        _lean_olean_ready(),
        "Prebuilt CnLaw .olean artifacts and Lean 4.36.0 runner required (covered by verify.py post-build step)",
    )
    def test_lean_calibration_files_compile_run_and_use_standard_axioms_only(self) -> None:
        # 1. Confirm native replay declaration policy (`CnLawAudit.checkReplayDeclarations`) accepts all 3 files.
        literals = ", ".join(json.dumps(verify.lean_file_path(p), ensure_ascii=False) for p in CALIBRATION_FILES)
        query = (
            "run_cmd do\n"
            f"  liftIO <| CnLawAudit.checkReplayDeclarations (← getEnv) #[{literals}]\n"
            '  liftIO <| IO.println "true"'
        )
        self.assertIs(verify.run_native_inventory_query(query), True)

        # 2. Run each file with `lake env lean --run` (zero warnings/errors, exit code 0) and audit every theorem's axioms.
        for path in CALIBRATION_FILES:
            rel = path.relative_to(ROOT).as_posix()
            run_out = verify.run_cmd(
                verify.lean_cmd(f"lake env lean --run {rel}"),
                cwd=ROOT,
                display_output=False,
            )
            self.assertNotIn("warning:", run_out, f"Lean warning detected while running {rel}:\n{run_out}")
            self.assertNotIn("error:", run_out, f"Lean error detected while running {rel}:\n{run_out}")

            src = path.read_text(encoding="utf-8")
            ns_match = re.search(r"(?m)^namespace\s+([\w.]+)", src)
            self.assertIsNotNone(ns_match, f"Missing namespace in {path.name}")
            ns = ns_match.group(1)
            thms = re.findall(r"(?m)^private\s+theorem\s+([A-Za-z0-9_]+)", src)
            self.assertTrue(thms, f"No private theorems found in {path.name}")

            prints = "\n".join(f"#print axioms {t}" for t in thms)
            end_marker = f"end {ns}"
            self.assertIn(end_marker, src)
            augmented = src.replace(end_marker, prints + "\n\n" + end_marker, 1)

            audit_out = verify.run_cmd(
                verify.lean_cmd("lake env lean --stdin"),
                cwd=ROOT,
                input_text=augmented,
                display_output=False,
            )
            self.assertNotIn("sorryAx", audit_out, f"sorryAx detected in {path.name}:\n{audit_out}")
            self.assertNotIn("warning:", audit_out, f"Lean warning in axiom audit of {path.name}:\n{audit_out}")
            self.assertNotIn("error:", audit_out, f"Lean error in axiom audit of {path.name}:\n{audit_out}")

            found_count = 0
            for m in re.finditer(
                r"'[^'\n]+'[ \t]+(?:does not depend on any axioms|depends on axioms:\s*\[([^\[\]]*)\])",
                audit_out,
            ):
                found_count += 1
                raw_axioms = m.group(1)
                if raw_axioms:
                    used = {ax.strip() for ax in raw_axioms.split(",") if ax.strip()}
                    self.assertTrue(
                        used <= ALLOWED_AXIOMS,
                        f"Disallowed axioms {used - ALLOWED_AXIOMS} in {path.name}:\n{m.group(0)}",
                    )
            self.assertEqual(
                found_count,
                len(thms),
                f"Expected {len(thms)} axiom audit records in {path.name}, got {found_count}:\n{audit_out}",
            )


if __name__ == "__main__":
    unittest.main()
