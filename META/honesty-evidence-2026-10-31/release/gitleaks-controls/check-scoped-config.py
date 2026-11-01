#!/usr/bin/env python3
"""Bounded read-only production-index scan plus isolated staged canary controls."""
import hashlib, json, os, re, subprocess, tempfile, time, tomllib
from pathlib import Path
ROOT = Path(__file__).resolve().parents[4]
OUT = Path(__file__).resolve().parent
OWN = ROOT / "META/honesty-evidence-2026-10-31"
CONFIG = OWN / "gitleaks-proof-evidence.toml"
BASE = "8662eb646037bcf304b973d225dbe65f7fb7b19a"
SOURCE = "PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjectiveDiscord.lean"
REPORTS = [
    "META/honesty-evidence-2026-10-31/declarations/selected-attempt-1/report.json",
    "META/honesty-evidence-2026-10-31/declarations/full-production-attempt-1/report.json",
    "META/honesty-evidence-2026-10-31/portfolio-18-audit/report.json",
]
CMD = ["gitleaks", "protect", "--staged", "--redact", "--verbose"]
def sha(data): return hashlib.sha256(data).hexdigest()
def git(*args): return subprocess.check_output(["git", *args], cwd=ROOT)
def file_sha(path): return sha(Path(path).read_bytes())
def scan(cwd, config, name):
    env = os.environ.copy()
    env.pop("GITLEAKS_CONFIG_TOML", None)
    env["GITLEAKS_CONFIG"] = str(config)
    started = time.time()
    result = subprocess.run(CMD, cwd=cwd, env=env, capture_output=True, timeout=90)
    combined = result.stdout + result.stderr
    text = re.sub(r"\x1b\[[0-9;]*m", "", combined.decode(errors="replace"))
    assert "config error" not in text.lower(), text
    # All scanner output uses its normal --redact switch. Only this redacted
    # stream and rule names are retained; synthetic tokens are not copied here.
    log = OUT / (name + ".redacted.log")
    log.write_text(text)
    return {"name": name, "command": CMD, "config_sha256": file_sha(config),
            "exit_code": result.returncode, "rules": re.findall(r"RuleID:\s+(\S+)", text),
            "elapsed_seconds": round(time.time() - started, 3),
            "log": log.name, "log_sha256": file_sha(log)}
def fixture(files, config, name):
    with tempfile.TemporaryDirectory(prefix="fixture-", dir=OUT) as tmp:
        tmp = Path(tmp)
        subprocess.run(["git", "init", "--quiet", str(tmp)], check=True)
        for path, data in files.items():
            dest = tmp / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_text(data)
        subprocess.run(["git", "add", "--", "."], cwd=tmp, check=True)
        return scan(tmp, config, name)
def main():
    output = OUT / "controls.json"
    assert not output.exists(), "Refuse to overwrite retained controls"
    raw = git("show", BASE + ":" + SOURCE)
    source_sha = sha(raw)
    assert source_sha == file_sha(ROOT / SOURCE)
    line = '      "' + SOURCE + '": "' + source_sha + '",'
    watched = [ROOT / p for p in REPORTS] + [ROOT / ".gitleaks.toml", ROOT / ".githooks/pre-commit", CONFIG]
    before = {str(p.relative_to(ROOT)): file_sha(p) for p in watched}
    index_before = sha(git("diff", "--cached", "--raw", "-z"))
    prior = tomllib.loads((ROOT / ".gitleaks.toml").read_text())
    current = tomllib.loads(CONFIG.read_text())
    assert current["extend"] == prior["extend"] == {"useDefault": True}
    assert current["rules"][:-1] == prior["rules"]
    assert {k:v for k,v in current.items() if k != "rules"} == {k:v for k,v in prior.items() if k != "rules"}
    added = current["rules"][-1]
    assert set(added) == {"id", "allowlists"} and added["id"] == "discord-api-token"
    allow = added["allowlists"][0]
    assert len(added["allowlists"]) == 1
    assert allow["condition"] == "AND" and allow["regexTarget"] == "line"
    assert len(allow["paths"]) == 3 and len(allow["regexes"]) == 1
    assert all(re.fullmatch(pattern, path) for pattern,path in zip(allow["paths"], REPORTS))
    assert all(pattern.startswith("^") and pattern.endswith("$") for pattern in allow["paths"] + allow["regexes"])
    assert re.fullmatch(allow["regexes"][0], line)
    assert all((ROOT / p).read_text().splitlines().count(line) == 1 for p in REPORTS)
    records = []
    def check(record, exit_code, rules):
        assert record["exit_code"] == exit_code, record
        assert sorted(record["rules"]) == sorted(rules), record
        record["passed"] = True
        records.append(record)
    exact = {p: (ROOT/p).read_text() for p in REPORTS}
    check(fixture(exact, ROOT / ".gitleaks.toml", "three-lines-existing-policy"), 1, ["discord-api-token"]*3)
    check(fixture(exact, CONFIG, "three-lines-scoped-policy"), 0, [])
    check(fixture({"outside/report.json": "{}\n" + line + "\n{}\n"}, CONFIG, "same-line-outside-path"), 1, ["discord-api-token"])
    changed = source_sha[:-1] + ("0" if source_sha[-1] != "0" else "1")
    check(fixture({REPORTS[0]: "{}\n" + line.replace(source_sha, changed) + "\n{}\n"}, CONFIG, "changed-hash-same-path"), 1, ["discord-api-token"])
    check(fixture({REPORTS[0]: "{}\n" + line + " " + "\n{}\n"}, CONFIG, "changed-line-same-path"), 1, ["discord-api-token"])
    check(fixture({".codex/config.toml": 'fixture = "not-a-credential"\n'}, CONFIG, "custom-private-config-rule"), 1, ["codex-private-config"])
    check(fixture({"synthetic/config.txt": 'api_key = "' + source_sha + '"\n'}, CONFIG, "custom-explicit-key-rule"), 1, ["explicit-hex-api-sync-key"])
    # Read the real, already-staged project diff with the hook's exact scanner
    # command. This neither modifies the index nor invokes/changes a hook.
    check(scan(ROOT, CONFIG, "actual-staged-hook-scanner"), 0, [])
    after = {str(p.relative_to(ROOT)): file_sha(p) for p in watched}
    index_after = sha(git("diff", "--cached", "--raw", "-z"))
    assert before == after and index_before == index_after
    record = {
      "schema_version": 1, "passed": True,
      "purpose": "Narrow public-fingerprint false-positive exception; no credential allowlist",
      "base_commit": BASE,
      "public_source_sha256": source_sha,
      "base_blob_id": git("rev-parse", BASE + ":" + SOURCE).decode().strip(),
      "head": git("rev-parse", "HEAD").decode().strip(),
      "base_blob_and_current_source_equal": raw == (ROOT/SOURCE).read_bytes(),
      "before_sha256": before, "after_sha256": after,
      "original_reports_config_hook_unchanged": before == after,
      "staged_diff_before_sha256": index_before,
      "staged_diff_after_sha256": index_after,
      "staged_index_unchanged": index_before == index_after,
      "all_default_rules_preserved": True,
      "repository_custom_rules_preserved": [r["id"] for r in prior["rules"]],
      "existing_repository_allowlists_preserved": current.get("allowlists") == prior.get("allowlists"),
      "new_allowlist_rule": added["id"], "new_allowlist_path_count": 3,
      "new_allowlist_condition": allow["condition"], "new_allowlist_target": allow["regexTarget"],
      "source_path": SOURCE,
      "scanner_binary": subprocess.check_output(["which", "gitleaks"], text=True).strip(),
      "scanner_binary_sha256": file_sha(subprocess.check_output(["which", "gitleaks"], text=True).strip()),
      "scanner_version": subprocess.check_output(["gitleaks", "version"], text=True).strip(),
      "controls": records,
      "limitations": ["No commit performed", "No hooks or global configuration modified", "Evidence exception matches exactly three paths AND one exact complete line"],
    }
    output.write_text(json.dumps(record, indent=2) + "\n")
    print(json.dumps({"passed": True, "controls": len(records), "receipt": str(output), "sha256": file_sha(output)}))
if __name__ == "__main__": main()
