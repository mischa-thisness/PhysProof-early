/-
TFNative.lean — SYNTHETIC FIXTURE for scripts/trust-factor.py
(tests/honesty-fraud-corpus; NOT built by lake; planted native_decide).

`tf_genuine_native` must be attributed a `native_decide` penalty (×0.6).
`tf_native_free` must NOT be flagged (its only native_decide mention is
in this comment and in a line comment below, both stripped).
-/

theorem tf_genuine_native : (2 : Nat) + 2 = 4 := by
  native_decide

-- native_decide mentioned in a comment only — must not flag:
theorem tf_native_free : (1 : Nat) + 1 = 2 := by
  decide
