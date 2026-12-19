"""Compilable inputs for direct downstream verification, including standalone tests."""
from collections.abc import Iterator
from pathlib import Path


def downstream_sources(root: Path) -> Iterator[str]:
    """Exclude aggregate roots, fixtures, caches and generator fragments."""
    for sub in ("CnLaw", "CnLawNormVerify", "scripts/judgments", "Tests/Semantics"):
        base = root / sub
        for path in sorted(base.rglob("*.lean")):
            if any(part.startswith(".") or part == "__pycache__" for part in path.relative_to(base).parts):
                continue
            yield path.relative_to(root).as_posix()
