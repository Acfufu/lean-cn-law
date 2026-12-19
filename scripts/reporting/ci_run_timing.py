"""Read completed Verify runs via gh or replay a local snapshot. No workflow writes."""
import argparse
from collections import Counter, defaultdict
from datetime import datetime
import json
import math
from pathlib import Path
import re
import subprocess

REPO = "lean-cn-law/lean-cn-law"
WORKFLOW = ".github/workflows/ci.yml"


def api(path, *flags):
    return subprocess.check_output(
        ["gh", "api", f"repos/{REPO}/actions/{path}", *flags],
        encoding="utf-8", errors="replace",
    )


def cache_results(log):
    """Keep outcomes only. Do not retain logs, primary keys or restore prefixes."""
    results = []
    active = False
    for line in log.splitlines():
        msg = line.partition(" ")[2]
        if msg.startswith("##[group]Run "):
            active = bool(re.match(r"^##\[group\]Run actions/cache(?:/restore)?@", msg))
            if active:
                primary = None
                results.append("unknown")
        elif active:
            if msg.startswith("  key: "):
                primary = msg.split(": ", 1)[1].strip()
            elif msg.startswith("Cache restored from key: "):
                restored = msg.split(": ", 1)[1].strip()
                if primary and restored and "***" not in primary + restored:
                    results[-1] = "exact" if primary == restored else "partial"
                active = False
            elif msg.startswith("Cache not found for input keys:"):
                results[-1] = "miss"
                active = False
    return results


def collect(run_id, logs):
    run = json.loads(api(f"runs/{run_id}"))
    if run["path"] != WORKFLOW or run["status"] != "completed" or run["run_attempt"] != 1:
        raise ValueError(f"{run_id}: expected a completed first Verify attempt")
    pages = json.loads(api(f"runs/{run_id}/attempts/1/jobs?per_page=100", "--paginate", "--slurp"))
    jobs = [job for page in pages for job in page["jobs"]]
    if len(jobs) != pages[0]["total_count"] or len({j["id"] for j in jobs}) != len(jobs):
        raise ValueError(f"{run_id}: incomplete or duplicate jobs")
    snapshot = {k: run[k] for k in ("id", "event", "conclusion", "created_at", "updated_at")}
    snapshot["jobs"] = []
    snapshot["cancelled_before_start"] = 0
    for job in jobs:
        if job["conclusion"] == "skipped":
            continue
        # A queued cancellation can have a synthetic started_at equal to
        # created_at, even after hours of waiting. It never used a runner.
        if (job["conclusion"] == "cancelled" and job.get("runner_id") == 0
                and not job.get("steps")):
            snapshot["cancelled_before_start"] += 1
            continue
        row = {k: job[k] for k in ("id", "name", "created_at", "started_at", "completed_at")}
        row["steps"] = [s for s in (job.get("steps") or []) if s["conclusion"] != "skipped"]
        count = sum(bool(re.match(r"^(Cache |Restore (?:pinned |Lake ))", s["name"]))
                    for s in row["steps"])
        outcomes = []
        if logs and count:
            try:
                outcomes = cache_results(api(f"jobs/{job['id']}/logs", "--allow-escape-sequences"))
            except subprocess.CalledProcessError:
                pass  # Expired or inaccessible logs are not cache misses.
        row["cache"] = outcomes + ["unknown"] * max(0, count - len(outcomes))
        snapshot["jobs"].append(row)
    return snapshot


def seconds(start, end):
    if not start or not end:
        return None
    diff = (datetime.fromisoformat(end) - datetime.fromisoformat(start)).total_seconds()
    return int(diff) if diff >= 0 else None


def percentile(values, p):
    sample = sorted(v for v in values if v is not None)
    if not sample:
        return "—"
    return sample[math.ceil(len(sample) * p / 100) - 1]


def display(value):
    return "—" if value is None else str(value)


def label(value):
    # Job names may include matrix values supplied by the workflow.
    return re.sub(r"[\x00-\x1f\x7f|<>\[\]`]", " ", str(value))


def report(runs):
    if not runs or len({r["id"] for r in runs}) != len(runs):
        raise ValueError("expected distinct runs")
    groups = defaultdict(list)
    for run in runs:
        if run["conclusion"] == "success" and not run["jobs"]:
            raise ValueError(f"{run['id']}: successful run has no jobs; refresh the snapshot")
        if run["conclusion"] == "cancelled" and "cancelled_before_start" not in run:
            raise ValueError("refresh cancelled snapshots without runner evidence")
        groups[run["event"], run["conclusion"]].append(run)
    return "# Verify timing (seconds)\n\n" + "\n\n".join(
        group_report(key, groups[key]) for key in sorted(groups)
    )


def group_report(key, runs):
    event, result = key
    lines = [f"## {label(event)} / {label(result)} ({len(runs)})", "",
             "| Run | Event | Result | Elapsed | Pre-verify gap | Verify | Job sum |",
             "|---|---|---|---:|---:|---:|---:|"]
    waits, costs, steps = defaultdict(list), defaultdict(list), defaultdict(list)
    cache = Counter()
    elapsed, gaps, observed = [], [], []
    for run in runs:
        jobs = run["jobs"]
        if len({job["id"] for job in jobs}) != len(jobs):
            raise ValueError(f"{run['id']}: duplicate job IDs in snapshot")
        summary = next((j for j in jobs if j["name"] == "verify"), {})
        ends = [j["completed_at"] for j in jobs if j["name"] in
                {"scope", "verify-core", "verify-advisory"} or j["name"].startswith("verify-regressions")]
        gap = seconds(max(ends), summary.get("started_at")) if ends and all(ends) else None
        total = seconds(run["created_at"], run["updated_at"])
        elapsed.append(total)
        gaps.append(gap)
        durations = []
        for job in jobs:
            name = job["name"]
            waits[name].append(seconds(job["created_at"], job["started_at"]))
            cost = seconds(job["started_at"], job["completed_at"])
            durations.append(cost)
            costs[name].append(cost)
            cache.update(job["cache"])
            for step in job["steps"]:
                duration = seconds(step.get("started_at"), step.get("completed_at"))
                if duration is not None:
                    steps[name, step["name"]].append(duration)
        observed.extend(durations)
        spent = sum(durations) if None not in durations else None
        verify = seconds(summary.get("started_at"), summary.get("completed_at"))
        link = f"[{run['id']}](https://github.com/{REPO}/actions/runs/{run['id']})"
        lines.append("| " + " | ".join(map(display, [
            link, run["event"], run["conclusion"], total, gap, verify, spent])) + " |")
    stopped = sum(r.get("cancelled_before_start", 0) for r in runs)
    known_seconds = sum(value for value in observed if value is not None)
    lines += ["", f"Observed job seconds: {known_seconds}; unknown durations: {observed.count(None)}; "
              f"cancelled before start: {stopped}"]
    for title, values in [("Elapsed", elapsed), ("Pre-verify gap", gaps)]:
        lines += ["", f"{title} P50 / P95: {percentile(values, 50)} / {percentile(values, 95)}"]
    lines += ["", "| Job | Wait P50 | Wait P95 | Execution P50 | Execution P95 |",
              "|---|---:|---:|---:|---:|"]
    for name in sorted(costs):
        stats = [percentile(group[name], p) for group in (waits, costs) for p in (50, 95)]
        lines.append("| " + " | ".join(map(str, [label(name), *stats])) + " |")
    lines += ["", "### Top steps by cumulative execution", "",
              "| Job / step | Samples | Sum | P95 |", "|---|---:|---:|---:|"]
    for (name, step), values in sorted(steps.items(), key=lambda item: -sum(item[1]))[:10]:
        lines.append(f"| {label(name)} / {label(step)} | {len(values)} | {sum(values)} | {percentile(values, 95)} |")
    known = cache["exact"] + cache["partial"] + cache["miss"]
    rate = f"{(known - cache['miss']) / known:.1%}" if known else "—"
    lines += ["", "Cache: " + ", ".join(f"{key}={cache[key]}" for key in
                                        ("exact", "partial", "miss", "unknown")),
              f"Restored / known: {rate}"]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--runs", nargs="+", type=int)
    source.add_argument("--offline", type=Path)
    parser.add_argument("--logs", action="store_true", help="read cache evidence from job logs")
    parser.add_argument("--save", type=Path, help="save a new JSON snapshot")
    args = parser.parse_args()
    if args.runs and (min(args.runs) < 1 or len(set(args.runs)) != len(args.runs)):
        parser.error("use distinct positive run IDs")
    if args.offline and (args.save or args.logs):
        parser.error("--offline cannot be combined with --logs or --save")
    try:
        runs = (json.loads(args.offline.read_text(encoding="utf-8")) if args.offline else
                [collect(r, args.logs) for r in args.runs])
        output = report(runs)
        if args.save:
            with args.save.open("x", encoding="utf-8", newline="\n") as f:
                json.dump(runs, f, ensure_ascii=False, indent=2)
                f.write("\n")
        print(output)
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
