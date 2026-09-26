# verify pexp-905m-01 (s911, independent re-derivation)
- F0: row at .process-experiments.jsonl:89 confirmed: baseline 9.85, horizon 3, created_session 905 (Mac-line 905m), note horizon s906..s908.
- F1: independent probe probes/verify905m01.py (current lei_lib.journal_insider_tokens): s906 38/4600=8.261, s907 14/2216=6.318, pooled 52/6816=7.6291. MATCHES measurer 7.629.
- F2: journal_paths() over sessions 906..908 returns only session-906.md, session-907.md (no sub-agent session-90x-*.md, no 908). s908 absent confirmed.
- F3: sensitivity 906+907+909+910 = 64/10286 = 6.222; s909 4.141, s910 2.601. MATCHES.
- F4: baseline at git 2303457d0 tree, all session-890..904*.md (journal_paths-equivalent glob) = 15 files, 490/49770 = 9.8453 -> 9.85. MATCHES.
- F5: scripts/lei_lib.py has no commits since 2303457d0 (git log 2303457d0..HEAD empty; git diff empty) — instrument identical for baseline and horizon. JOURNAL/*.md unmodified in working tree. VERDICT: agree, value 7.629, delta -2.22 improved (n=2 journals, caveat stands).
