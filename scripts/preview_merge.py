#!/usr/bin/env python3
"""预检当前仓库两个本地提交。退出码 0 无冲突，1 有冲突，2 无法预检。"""

import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile


# Exact whole-file outputs only. Directories also contain unrelated files,
# and sync_registry --all updates hand-written pages in place.
GENERATORS = {
    "build_skeleton.py": {
        "CnLaw/Generated/CorpusDigests.lean",
        "CnLaw/Generated/DatedReferenceData.lean",
        "CnLaw/Generated/EditionHistory.lean",
        "CnLaw/Generated/SkeletonProofs.lean",
        "reports/citation_index.json",
        "reports/civil_structure_refs.json",
        "reports/skeleton_audit.json",
    },
    "search_boundaries.py": {"CnLaw/Generated/BoundaryWitnesses.lean"},
    "sync_registry.py --sync-imports": {"CnLaw.lean"},
    "build_defect_ledger.py": {"results/unified_defects_ledger.json"},
    "build_site.py": {"site/research/phase-3.html", "site/en/research/phase-3.html"},
}


def git(*args: str, cwd: Path | None = None, allowed=(0,)) -> subprocess.CompletedProcess:
    # Ignore inherited repository paths and user-configured merge drivers.
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1",
               GIT_ALLOW_PROTOCOL="", GIT_NO_LAZY_FETCH="1", GIT_NO_REPLACE_OBJECTS="1")
    result = subprocess.run(["git", *args], cwd=cwd, env=env, capture_output=True)
    if result.returncode not in allowed:
        raise ValueError(result.stderr.decode("utf-8", "replace").strip() or f"git {args[0]} failed")
    return result


def commit(revision: str) -> str:
    if not revision or revision.startswith(("-", "^")) or ":" in revision:
        raise ValueError("请输入本地提交或引用")
    result = git("-c", "core.warnAmbiguousRefs=true", "rev-parse", "--verify",
                 "--end-of-options", revision + "^{commit}")
    if result.stderr:  # Git may resolve an ambiguous branch/tag with a warning.
        raise ValueError(result.stderr.decode("utf-8", "replace").strip())
    return result.stdout.decode("ascii").strip()


def preview(left: str, right: str) -> list[str]:
    # --write-tree creates objects even without a checkout. Keep them in a
    # disposable bare repository, reading the source object store as an alternate.
    info = git("rev-parse", "--show-object-format", "--path-format=absolute",
               "--git-path", "objects", "--git-path", "shallow")
    fmt, objects, shallow = info.stdout.decode("utf-8").splitlines()
    with tempfile.TemporaryDirectory() as directory:
        repo = Path(directory)
        git("init", "--bare", "--template=", f"--object-format={fmt}", cwd=repo)
        alternates = repo / "objects/info/alternates"
        alternates.parent.mkdir(exist_ok=True)
        alternates.write_text(objects + "\n", encoding="utf-8", newline="\n")
        if Path(shallow).exists():
            (repo / "shallow").write_bytes(Path(shallow).read_bytes())
        result = git("merge-tree", "--write-tree", "--name-only", "--no-messages",
                     "-z", left, right, cwd=repo, allowed=(0, 1))

    # The first NUL-terminated field is a temporary tree ID, never a path.
    tree, *paths = result.stdout.rstrip(b"\0").split(b"\0")
    if not tree:
        raise ValueError(result.stderr.decode("utf-8", "replace").strip() or "Git 未返回试合结果")
    if result.returncode == 1 and not paths:
        raise ValueError("Git 报告冲突但未列出路径，请人工检查")
    return [p.decode("utf-8", "surrogateescape") for p in paths]


def report(paths: list[str]) -> None:
    if not paths:
        print("Git 未报告合并冲突。仍需审查差异并核验生成物。")
        return

    manual = [p for p in paths if not any(p in outputs for outputs in GENERATORS.values())]
    print(f"Git 报告 {len(paths)} 个冲突路径。")
    if manual:
        print("人工处理（含混合文件和未知路径，请保留双方手写内容）")
        for path in manual:
            print("  " + json.dumps(path, ensure_ascii=not path.isprintable()))
    if len(manual) < len(paths):
        print("生成物（先核对双方源文件和生成器，确认可信后再重生成并检查）")
        for script, outputs in GENERATORS.items():
            conflicts = outputs.intersection(paths)
            if conflicts:
                for path in sorted(conflicts):
                    print("  " + path)
                print(f"    python scripts/{script}")
                print(f"    python scripts/{script} --check")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("left")
    parser.add_argument("right")
    args = parser.parse_args()
    try:
        left, right = commit(args.left), commit(args.right)
        paths = preview(left, right)
    except (OSError, ValueError) as error:
        print(f"无法预检：{error}", file=sys.stderr)
        return 2
    print(f"{left} + {right}")
    report(paths)
    return 1 if paths else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8", errors="backslashreplace")
    raise SystemExit(main())
