#!/usr/bin/env python3
"""Build the sidequest's public data and handoff ledger from authored records.

No upstream code is executed. Audit judgments retain their original author and
source-inspection grade; integration receipts are a separate, explicit layer.
"""
import hashlib
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REVIEW = ROOT / "META/openai-math-review-2026-10-06"
OUTPUT = ROOT / "dashboard/src/data/openai-math.json"


def build():
    state = json.loads((REVIEW / "integration.json").read_text())
    families = json.loads((REVIEW / "families_merged.json").read_text())
    assert len(families) == len({f["n"] for f in families}) == 372
    assert len(state["actions"]) == 17
    assert len({a["id"] for a in state["actions"] + state["stale"]}) == 35
    statuses = {"queued", "in_progress", "done", "partial", "refuted", "review_needed"}
    for row in state["actions"] + state["stale"]:
        assert row["status"] in statuses, row["id"]
        if row["status"] in {"done", "refuted"}:
            assert row["evidence"], f"{row['id']} needs evidence"
    verdicts = {}
    for path in sorted((REVIEW / "units").glob("*/*.jsonl")):
        if path.parent.name.startswith(("J_", "K_")):
            continue
        for line in path.read_text().splitlines():
            if line.strip():
                verdict = json.loads(line)
                verdicts[str(verdict["family"]).zfill(3)] = verdict
    for row in families:
        verdict = verdicts[row["n"]]
        row["manuscript_claim"] = verdict.get("manuscript_claim", "")
        row["source_evidence"] = verdict.get("evidence", [])
        row["upstream_url"] = (state["source_url"] + "/blob/" + state["source_commit"]
                               + ("/lean/docs/" + row["n"] + ".md" if row["lean_n"] else "/CONTENTS.md"))
    state["families"] = families
    state["counts"] = {
        "families": len(families), "tiers": dict(Counter(f["tier"] for f in families)),
        "lean_backed_families": sum(bool(f["lean_n"]) for f in families),
        "challenges": sum(f["lean_n"] for f in families),
        "scope": dict(Counter(f["scope"] for f in families if f["lean_n"])),
        "actions": dict(Counter(a["status"] for a in state["actions"])),
    }
    state["receipts"] = []
    for path in sorted((REVIEW / "receipts").glob("*")):
        if path.is_file() and path.suffix in {".json", ".log", ".txt"}:
            content = path.read_text()
            assert len(content) <= 256_000, f"Receipt too large: {path}"
            state["receipts"].append({"name": path.name, "text": content,
                                      "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    encoded = json.dumps(state, ensure_ascii=False, indent=2) + "\n"
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(encoded)
    lines = ["# OpenAI math integration ledger", "", "Author: Codex. " + state["updated_at"], "",
             "This is generated from `integration.json`. The original audit remains unchanged.", "",
             "Source inspection, local builds, independent replay and publication are distinct checks.", "",
             "| ID | Action | Status | Evidence / next step |", "|---|---|---|---|"]
    def cell(value):
        return str(value).replace("|", " / ").replace("\n", " ")
    for row in state["actions"] + state["stale"]:
        evidence = "; ".join(row["evidence"]) or row["note"]
        lines.append("| " + " | ".join(map(cell, [row["id"], row.get("title", row.get("target")), row["status"], evidence])) + " |")
    lines += ["", "## Next decisions", ""]
    for decision in state["next_decisions"]:
        lines += [f"- `{decision['id']}`: {decision['question']} {decision['next_step']}"]
    (REVIEW / "INTEGRATION-LEDGER.md").write_text("\n".join(lines) + "\n")
    print(f"OpenAI math dashboard: {len(families)} families, {len(state['actions'])} actions, "
          f"{len(state['stale'])} stale-text findings; {len(encoded.encode())} bytes")


if __name__ == "__main__":
    build()
