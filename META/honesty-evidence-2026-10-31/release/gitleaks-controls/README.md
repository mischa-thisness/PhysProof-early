# Scoped secret-scan exception for immutable proof evidence

The retained source-fingerprint reports are unchanged. The configured scanner now passes the actual staged diff; all eight controls in `controls.json` passed. This is a local staged secret-scan result, not a commit, integration, or proof-acceptance receipt.

The override copies the complete repository `.gitleaks.toml` byte for byte, then appends one rule-specific exception. It preserves built-in defaults (`useDefault = true`), both custom repository rules, and every pre-existing allowlist. The sole added exception applies to `discord-api-token`: the file must be one of the three exact anchored report paths **and** the complete line must equal the recorded public source-fingerprint line. The line's hash was recomputed from `git show 8662eb646037bcf304b973d225dbe65f7fb7b19a:<source>` and the current source file; both match. The exact source path, public hash, Git blob ID, report hashes, scanner binary hash, and unchanged index/config/hook checks are recorded in `controls.json`.

The three report paths are:

- `META/honesty-evidence-2026-10-31/declarations/selected-attempt-1/report.json`
- `META/honesty-evidence-2026-10-31/declarations/full-production-attempt-1/report.json`
- `META/honesty-evidence-2026-10-31/portfolio-18-audit/report.json`

The anchored line pattern accepts only the scanner's optional leading newline plus the exact line contents, including six leading spaces and the final comma. The noncapturing groups in the literal hash separate its text representation in the config without introducing any alternatives or wildcards. An initial string-anchor attempt failed on interior lines because the installed scanner includes the preceding newline in its line target. That failed staged scan and its config are retained as `initial-anchoring-failed-staged-scan.redacted.log` and `initial-config-attempt.toml`; they are not the accepted configuration. The final positive fixture uses all three complete original report files, rather than a one-line approximation.

[Gitleaks configuration documentation](https://github.com/gitleaks/gitleaks#configuration) documents default-rule inheritance, rule-specific allowlists, `condition = "AND"`, `regexTarget = "line"`, and configuration precedence. No hooks, global configuration, repository root config, default rules, or original reports were modified.

Recorded identities:

- Accepted config SHA-256: `57b629c2297510ee3b05d9e9a97d6f372bf5251dddedea86d866f759e955c36f`
- Original repository config SHA-256: `6d277d506741414001a268cad7c4ef81b2e15c902f5956309ca1aa9478b7e5e0`
- Controls receipt SHA-256: `95db471e7e773f55cfbc303423e751fd55160c378550619b43fe76686e9fa0f9`

Controls use isolated temporary Git repositories, removed after each test. They establish that the existing policy detects all three original false positives; the scoped config clears precisely those complete reports; an identical line outside the allowed paths, a changed hash at an allowed path, and a line with an extra trailing space remain detected. Separate canaries confirm both custom repository rules still detect their targets. The last control runs the hook's exact scanner command on the real staged index and passes with zero findings. All scanner logs are redacted. The project index, original reports, hook, and root config are unchanged across the scan.

From the worker checkout, the normal scanner command is:

```sh
GITLEAKS_CONFIG=/home/mischa/.codex/worktrees/honesty-evidence-2026-10-31/PhysProof/META/honesty-evidence-2026-10-31/gitleaks-proof-evidence.toml gitleaks protect --staged --redact --verbose
```

After the task owner stages the new scoped config and these control records, the normal signed commit command is:

```sh
GITLEAKS_CONFIG=/home/mischa/.codex/worktrees/honesty-evidence-2026-10-31/PhysProof/META/honesty-evidence-2026-10-31/gitleaks-proof-evidence.toml git commit -S -m "Strengthen proof evidence and release admission"
```

This scoped environment variable leaves the normal commit hook enabled. The actual commit hook rescans whatever the owner ultimately stages. Future different hashes, file paths, or line formatting are not covered by this exception and require separate review.

`check-scoped-config.py` is the retained control program. It refuses to overwrite its completed `controls.json` receipt; reproduce it in an isolated copy of this evidence directory if needed, preserving this accepted record.
