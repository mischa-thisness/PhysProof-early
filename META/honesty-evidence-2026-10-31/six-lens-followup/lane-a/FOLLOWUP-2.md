# Final name-identity tightening

An additional self-review guard rejects an explicit `compiled_name` that contradicts the tracked declaration name. It cannot relabel an unrelated declaration in the same module. The positive explicit-name control still passes.

Final validation is retained in `validation-revision-2/validation-receipt.json`: **52** honesty, **37** cache and **7** root-module tests pass (**96** total), together with **16** killed mutation controls, syntax, whitespace and unchanged 650/565 corpus arithmetic. No Lean build or fresh census query was run. The prior shared receipt and its original named logs remain byte-identical; revision 2 is additive.

The final helper SHA-256 is `c4f532757b9207b5a46d5ef8f2031d0c67c044e55583eedb3c777a5db184f749`. API shape and review dispositions are unchanged. Five obsolete synthetic-name records remain unknown, and public consumer migration remains the separate Gemini handoff.
