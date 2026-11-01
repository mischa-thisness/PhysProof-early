#!/usr/bin/env python3
"""Produce a review-only owner patch from exact Git objects; no live-file edits."""
from pathlib import Path
import ast
import difflib
import hashlib
import json
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
BASE = '6e341a1436d059a9c86ec545f910422becbad5ae'
PATHS = ('scripts/verify-checkout.py', 'Makefile', '.build.yml')


def replace(text, old, new):
    assert text.count(old) == 1, f'Expected one exact replacement anchor: {old[:70]!r}'
    return text.replace(old, new, 1)


def original(path):
    return subprocess.check_output(['git', 'show', BASE + ':' + path], cwd=ROOT, text=True)


ADDED_FUNCTION = '''def prepare_proof_evidence(output, env):
    """Produce external evidence, preserving semantic review as a separate gate.

    Exit 3 from the declaration producer means complete extraction awaiting
    review. Keep that actual exit code in this separate phase; it is neither a
    failed Lean build nor semantic approval. The caller returns 3 while review
    remains pending, even when its legacy build/tooling receipt is green.
    """
    evidence = {"requested": True, "generation_passed": False,
                "semantic_review_status": "review_required", "release_admitted": False,
                "steps": [], "artifacts": {}, "errors": [],
                "claim": "Compiled metadata and test evidence; explicit release admission and trusted review are separate."}
    declarations = output / "declarations"
    census = output / "census"
    commands = [
        ("compiled-honesty-controls", ["python3", "scripts/compiled-honesty-check.py",
                                      "--output", str(output / "compiled-honesty")]),
        ("declaration-audit", ["python3", "scripts/proof-declaration-audit.py", "export",
                               "--root", str(ROOT), "--all-modules",
                               "--contracts", str(ROOT / "verification/proof-contracts.json"),
                               "--output", str(declarations), "--timeout", "7200"]),
        ("release-census", ["python3", "scripts/axiom-closure-census.py", "--force",
                            "--output-dir", str(census), "--timeout", "1800"]),
        ("release-census-status", ["python3", "scripts/axiom-closure-census.py", "--status",
                                   "--output-dir", str(census)]),
        ("ordinary-envcheck", ["bash", "scripts/envcheck.sh", "--force"]),
    ]
    for name, command in commands:
        evidence["steps"].append(run_step(name, command, ROOT, output, env))
    by_name = {row["name"]: row for row in evidence["steps"]}
    try:
        report = json.loads((declarations / "report.json").read_text())
        status = report.get("status")
        evidence["declaration_policy_status"] = status
        evidence["semantic_review_needed"] = report.get("semantic_review_needed")
        evidence["declaration_report_exit_code"] = by_name["declaration-audit"]["exit_code"]
        policy_code = {"pass": 0, "review_required": 3}.get(status)
        extraction_complete = (policy_code is not None and by_name["declaration-audit"]["exit_code"] == policy_code
                               and report.get("coverage", {}).get("complete") is True
                               and report.get("violations") == [] and report.get("unknown_reasons") == [])
        if not extraction_complete:
            evidence["errors"].append("Declaration extraction/policy failed or is incomplete/unknown.")
        if not all(row["exit_code"] == 0 for name, row in by_name.items() if name != "declaration-audit"):
            evidence["errors"].append("A production census, replay or compiled-control phase failed.")
        if not evidence["errors"]:
            replay = output / "envcheck"
            replay.mkdir()
            shutil.copyfile(ROOT / ".lake/envcheck-coverage.json", replay / "coverage.json")
            shutil.copyfile(ROOT / ".envcheck-result", replay / "result.txt")
            required = [declarations / "report.json", declarations / "snapshot.json",
                        declarations / "declarations.raw.jsonl", declarations / "source-artifact-binding.json",
                        declarations / "build.command.json", declarations / "export.command.json",
                        declarations / "build.log", declarations / "export.log",
                        census / ".axiom-closure-census.json", census / ".axiom-closure-pure.json",
                        output / "compiled-honesty/receipt.json", replay / "coverage.json", replay / "result.txt"]
            required += [output / row["log"] for row in evidence["steps"]]
            evidence["artifacts"] = {str(path.relative_to(output)): sha(path) for path in required}
            evidence["generation_passed"] = True
    except (OSError, ValueError, TypeError, KeyError) as error:
        evidence["errors"].append(f"Incomplete retained proof evidence: {type(error).__name__}: {error}")
    # Never mint an approval or convert an initial review_required report to pass.
    # Even a later unchanged-baseline report needs an external reviewed attestation.
    return evidence


'''


def changed_files():
    old = {p: original(p) for p in PATHS}; new = dict(old)
    text = new['scripts/verify-checkout.py']
    text = replace(text, 'def main():\n', ADDED_FUNCTION + 'def main():\n')
    text = replace(text,
        '        ("catalogue-classification", ["python3", "scripts/classify-proof-kind.py"]),',
        '        # The strict classifier requires current compiled evidence, not an mtime cache.\n'
        '        ("compiled-census", ["python3", "scripts/axiom-closure-census.py", "--force", "--publish-mode", "--timeout", "1800"]),\n'
        '        ("catalogue-classification", ["python3", "scripts/classify-proof-kind.py"]),')
    text = replace(text,
        '        ("kernel-wrapper-tests", ["python3", "tests/test-verify-kernels.py"]),',
        '        ("kernel-wrapper-tests", ["python3", "tests/test-verify-kernels.py"]),\n'
        '        ("proof-evidence-tests", ["make", "test-proof-evidence"]),')
    text = replace(text,
        '    args = ap.parse_args()\n',
        '    ap.add_argument("--proof-evidence", action="store_true",\n'
        '                    help="prepare production census, declarations, compiled controls and ordinary replay; exits 3 pending explicit review")\n'
        '    args = ap.parse_args()\n'
        '    if args.proof_evidence and args.kernel_manifest is None:\n'
        '        ap.error("--proof-evidence requires --kernel-manifest; selected certification remains separate")\n')
    text = replace(text,
        '    env = os.environ.copy()\n',
        '    receipt["proof_evidence"] = {"requested": args.proof_evidence, "generation_passed": False,\n'
        '                                 "semantic_review_status": "not_established", "release_admitted": False}\n'
        '    env = os.environ.copy()\n')
    text = replace(text,
        '               GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")',
        '               GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1", PYTHONDONTWRITEBYTECODE="1")')
    text = replace(text,
        '            if not all(p["matches_pin"] for p in receipt["dependencies"]):\n'
        '                receipt["errors"].append("Missing, dirty or mismatched dependency checkout.")\n',
        '            if not all(p["matches_pin"] for p in receipt["dependencies"]):\n'
        '                receipt["errors"].append("Missing, dirty or mismatched dependency checkout.")\n'
        '            if args.proof_evidence:\n'
        '                if receipt["errors"] or not all(step["exit_code"] == 0 for step in receipt["steps"]):\n'
        '                    receipt["errors"].append("Proof evidence was not prepared because an earlier verification phase failed.")\n'
        '                else:\n'
        '                    receipt["proof_evidence"] = prepare_proof_evidence(out, env)\n'
        '                    if not receipt["proof_evidence"]["generation_passed"]:\n'
        '                        receipt["errors"].extend(receipt["proof_evidence"]["errors"])\n')
    text = replace(text,
        '    (out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\\n")\n',
        '    # "passed" retains its existing build/tooling meaning; publication is not admitted here.\n'
        '    receipt["publication_admitted"] = False\n'
        '    receipt["overall_status"] = ("failed" if not receipt["passed"] else\n'
        '                                 "review_required" if args.proof_evidence else "build_tooling_passed")\n'
        '    receipt["exit_code"] = 1 if not receipt["passed"] else 3 if args.proof_evidence else 0\n'
        '    (out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\\n")\n')
    text = replace(text,
        '    return 0 if receipt["passed"] else 1\n',
        '    return receipt["exit_code"]\n')
    ast.parse(text)
    new['scripts/verify-checkout.py'] = text
    text = new['Makefile']
    text = replace(text, '.PHONY: test test-dashboard test-bound-widening honesty-self-test install-hooks',
                   '.PHONY: test test-dashboard test-bound-widening honesty-self-test install-hooks test-proof-evidence proof-evidence-prepare')
    text = replace(text, 'test: test-bound-widening honesty-self-test\n',
                   'test: test-bound-widening honesty-self-test test-proof-evidence\n')
    targets = '''# Fast offline proof-evidence controls. Compiled Lean mutation controls run
# separately in the explicit disposable-checkout preparation pipeline below.
test-proof-evidence:
	@python3 -B tests/test-honesty-evidence.py
	@python3 -B tests/test-axiom-census-cache.py
	@python3 -B tests/test-census-contract-root-module.py
	@python3 -B tests/test-proof-declaration-audit.py
	@python3 -B tests/test-compiled-honesty.py
	@python3 -B tests/test-validate-proof-release.py

# Full verification in a clean disposable clone, with external retained outputs.
# Exit 3 means evidence is available but explicit review/admission remains pending.
proof-evidence-prepare:
	@test -n "$(PROOF_EVIDENCE_OUTPUT)" || { echo "Set PROOF_EVIDENCE_OUTPUT to a new directory outside this clone" >&2; exit 2; }
	@python3 -B scripts/verify-checkout.py --output "$(PROOF_EVIDENCE_OUTPUT)" \\
	  --kernel-manifest verification/selected-theorems.json --proof-evidence

'''
    text = replace(text, 'test-dashboard:\n', targets + 'test-dashboard:\n')
    new['Makefile'] = text
    text = new['.build.yml']
    text = replace(text, '        --kernel-manifest verification/selected-theorems.json || rc=$?',
                        '        --kernel-manifest verification/selected-theorems.json --proof-evidence || rc=$?')
    text = replace(text,
        '      # SourceHut uploads artifacts only for successful jobs. A failed job keeps\n',
        '      # Exit 3 preserves the explicit semantic-review boundary. This job does\n'
        '      # not mint an approval, admit a release, or publish. Retained evidence\n'
        '      # is consumed by the named publisher after an external review record.\n'
        '      # SourceHut uploads artifacts only for successful jobs. A failed job keeps\n')
    new['.build.yml'] = text
    return old, new


if __name__ == '__main__':
    old, new = changed_files()
    patch = ''.join(''.join(difflib.unified_diff(old[p].splitlines(True), new[p].splitlines(True),
                                              fromfile='a/' + p, tofile='b/' + p)) for p in PATHS)
    with (OUT / 'integration-wiring.patch').open('x') as stream: stream.write(patch)
    manifest = {'base_commit': BASE, 'paths': {p: {
        'base_sha256': hashlib.sha256(old[p].encode()).hexdigest(),
        'proposed_sha256': hashlib.sha256(new[p].encode()).hexdigest()} for p in PATHS},
        'patch_sha256': hashlib.sha256(patch.encode()).hexdigest(),
        'scope': 'Review-only patch; no actual owner files edited or integration run.'}
    with (OUT / 'integration-wiring-source.json').open('x') as stream: json.dump(manifest, stream, indent=2); stream.write('\n')
    print(json.dumps(manifest, indent=2))
