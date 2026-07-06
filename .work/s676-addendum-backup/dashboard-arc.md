## Addendum (2026-06-20) — the campaign made self-sustaining + a live metric

A third, interactive arc this session turned the validation-derivation campaign from
a thing I *do* into a thing the project *carries* without me:

- **Standing directive.** Pinned the campaign in `DIRECTIVES.md` (read every session,
  surfaced in the briefing's directive audit, takes precedence over CLAUDE.md
  defaults) — so `loop-start` keeps building it (the auto-ranked briefing scores the
  open *sorry* pool, but new derivation modules aren't sorrys, so without the pin the
  loop drifts). Retires when all reachable S/M/L-tier bounds are derived.
- **Live `⊢ N derived` header chip.** A counter in `push-dashboard.sh` greps the
  `*_matches_derived` theorems from source and nests the count in `sorry_db` (so it
  round-trips the `/api/sync` whitelist with no API change); a clickable chip in
  `shell.js` renders it with a witness-depth explainer. Self-updating each pass.
- **Accuracy pass (6 → 8), honest by construction.** Making the chip accurate for the
  *whole* campaign ran an 8-way adversarial recon — and the result was to **undercount,
  not inflate**: added `de_sitter_entropy_log10_matches_derived` (genuine) and renamed
  the already-genuine `higgs_vev_matches_fermi_derivation` → `higgs_vev_matches_derived`;
  *excluded* Myrheim-Meyer / Rydberg / su(3) dim=8 (no measurement), no-cloning (5/6
  still asserted), Holevo / Tsirelson (ceiling / exact-equality, not a band match).
  Counting those as band-matches would be the metric-gaming the campaign exists to
  prevent. The chip's explainer states this scope. Full build 8617 jobs.
- **The honesty cost I paid.** A bare `git commit` (no pathspec) for heartbeat 388 swept
  a concurrent loop's pre-staged `Pauli.lean` into my commit, and because the import line
  had landed in `4a101ae6b` one commit earlier, that intermediate commit is transiently
  broken (import without file). HEAD is consistent + green; recorded the sharpened lesson
  ([[project_concurrent_committer_main]], s676): `git commit -- <paths>` *every* time,
  even a 2-file heartbeat.

Heartbeats 387 ("the campaign that keeps itself") and 388 ("undercount on purpose")
