# Independent release-validator API boundary review

No blocker found in the bounded review of survivor #19 and portable-content versus exact-release identity, at validator SHA-256 `791784000352f0b26219c8e0a58ce4fb06245fc2674c1fce7a847e5f02ba5532`.

`execution_environment` (line 107) supplies fixed host PATH, removes caller shell/elan/loader variables and suppresses optional Git hooks relevant to these reads. `validate` runs `kernel_check` before census capture (lines 753–756). `kernel_check` hashes the explicitly selected binaries and full runtime/stdlib inventory before the first selected Lean execution (lines 454–463). `census_check` passes that prefix and the explicit minimal environment into Lane A's API (lines 560–564); it does not invoke ambient elan.

Semantic content equality at contract line 633 excludes diagnostic paths/commit metadata only. Exact source commit/tree and actual source bytes remain independently required at lines 607–615; kernel source snapshot equality remains at line 443, and final full binding/source snapshots are checked again at lines 771–774. Thus a portable census does not authorize a later source commit or substitute for the private rebuild/kernel records.

The envcheck fingerprint selector (lines 788 onward) passes the selected Lean path as an argument into fixed shell code, supports only `elan which lean`, and refuses every other request. Four independent synthetic controls pass: poisoned ambient hooks/PATH, unverified explicit toolchain rejected before execution, portable census with later-commit release refusal, and selector rejection of unsupported elan requests. Exact command, hashes and output are retained in `c-api-boundary-review.json` and `.log`.

This is a bounded source/fixture review. It does not authenticate the origin of retained execution records or establish a new release; the validator states that trust boundary explicitly. No C-owned file was changed.
