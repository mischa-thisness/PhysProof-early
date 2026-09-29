# refute-counts-C-08 findings (adversarial refuter of counts C-08)

## F1 (info, REASONED) — detector regexes reproduce exactly as C-08 states
scripts/detect-modesty-drift.py:122 `AXIOM_TOKEN_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_']*_axiom\b")`;
:135-141 `LEGACY_NAME_DECL_RE` requires `([^\s({\[:]*_axiom)\b`. Both require a `_axiom` suffix.
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` ends in `_spectrum` → outside both. Confirmed by reading.

## F2 (info, REASONED) — fleet run + report reproduce: 0 mentions of the name
META/s913-land-verify/counts/out.detect-modesty-drift.txt: 442 lines, grep name → rc=1 (0 hits).
.modesty-audit-report.json (generated 2026-09-29T16:47:33Z): dead_axiom_narration=98, closed_sorry_advertising=2,
stale_discharge_narration=0, allowlisted=13; 0 mentions of the name. Matches C-08's numbers.

## F3 (info, REASONED) — paper sentence reproduces at Papers/bootstrap/index.html:952
Line 952: "<em>The one in-scope L3 axiom is named-but-not-retired.</em> The <code>mathlib_debt_spectralMeasure_vanishes_off_spectrum</code> axiom at <code>Targets/ItFromBitBridge.lean:359</code> ...".
ALSO line 901 narrates it as a live scope axiom ("The reader should know there is one: ... declared at Targets/ItF...") — a second stale sentence C-08 does not cite.
dashboard/src/assets/bootstrap-paper.js:5 is a one-line JS string of the whole HTML; 'named-but-not-retired' 1 hit there (grep).

## F4 (medium → affects C-08's fix wording, REASONED) — the ":359" line number was ALREADY stale before s913
`git show 45a20ce86:PhysProof/Targets/ItFromBitBridge.lean | grep -n` → `axiom mathlib_debt_spectralMeasure_vanishes_off_spectrum` at line 467 in the PRE-session tree, not 359.
Post-landing HEAD: `theorem ...` at line 481 (assert_no_sorry at :794). So the paper's location claim was stale independent of s913; C-08's suggested paper sentence repeats "(then at ItFromBitBridge.lean:359)" — that parenthetical is not true of the pre-session tree. Needs the publication-commit check (pending).

## F5 (info, REASONED) — the paper half of C-08 is a DUPLICATE of prose lens F-P2-01 (medium) / F-P2-03 (low)
META/s913-land-verify/prose/findings.md:96-113 already reports index.html:901 + :952 + bootstrap-paper.js:5 as stale ("named-but-not-retired"),
with a corrected sentence that (correctly) drops the line number and dates the claim to V0.1. F-P2-03 covers the paper SOURCE files
(CHAPTER-PLAN.md, drafts/09-reproducibility.tex, predrafting/*). C-08 adds only the detector-blind-spot half (= counts F-C4a2).

## F6 (medium, REASONED — reproduced with scratch-root runs) — C-08 UNDER-COUNTS the stale prose: FOUR sentences, not one
Papers/bootstrap/index.html:351 ("The single canonical-scope axiom (mathlib_debt_... at Targets/ItFromBitBridge.lean:359 ...)"),
:901 ("The reader should know there is one: ... declared at ...:359 ... Its retirement plan is ..."), :952 (cited), :961 ("The one in-scope
L3 axiom, mathlib_debt_... at ItFromBitBridge.le[an:359] ..."). RUN C below fires on all four once the token is dead+`_axiom`-shaped.

## F7 (high for the FIX, REASONED — empirical, scratch --root runs of the real script, no report write) — the suggested detector fix is self-defeating
Scratch root = {Papers/bootstrap/index.html, PhysProof/Targets/ItFromBitBridge.lean} copied verbatim; `python3 scripts/detect-modesty-drift.py --root <scratch> --json`.
RUN A (as-is): dead_axiom_narration=3 (other tokens), name hits = 0.  → reproduces the miss.
RUN B (token renamed to `..._off_spectrum_axiom` in BOTH the paper and the Lean file, i.e. the theorem keeps the legacy `_axiom` name — exactly the
  "retired-in-place" shape C-08's fix proposes to recognise): name hits = 0. LEGACY_NAME_DECL_RE (line 722) adds the theorem's name to
  live_base_names and check_dead_axioms line 525 SKIPS any token in live_base_names. So "treat a theorem of such a name as retired-in-place;
  then index.html:952 fires" is the OPPOSITE of what the script does: retired-in-place names are exempt by design (comment at :132-135:
  "The name is live; prose mentioning it is never dead-name drift").
RUN C (paper token `_axiom`-shaped, Lean declaration deleted = a genuinely dead name): name hits = 4 (index.html:351, :901, :952, :961,
  self_annotated=False). So the token shape gates dead-name detection, but this retirement is NAME-PRESERVING, and name-preserving
  retirements are invisible to the detector by its legacy rule regardless of token shape. The correct fix is a NEW check
  ("a live name declared `theorem` is narrated as `axiom`/'named-but-not-retired'/'retirement plan' within the window, no qualifier"),
  not a wider token set.
.modesty-audit-report.json untouched by these runs (mtime 10:47, pre-existing ' M' from the fleet run; --root skips the write).

## F8 (medium for the FIX, REASONED) — the fix's ledger-parsing branch cannot see this name: 460a785f1 REMOVED it from mathlibDebtItems
git diff 45a20ce86 460a785f1 -- PhysProof/Axioms/MathLibDebt.lean: `-    "mathlib_debt_spectralMeasure_vanishes_off_spectrum",` (baseline :759);
HEAD has no quoted element, only the `-- RETIRED s913:` comment at :773. A retirement removes the name from the ledger list, so parsing
mathlibDebtItems/frontierResearchItems yields the LIVE debt set, never the retired one. Only the `mathlib_debt_` prefix branch would
reach the name — and F7 shows the legacy exemption then suppresses it anyway.

## F9 (info, KERNEL-CHECKED) — the core fact reproduces: the name is a theorem on the standard axioms only
Probe META/s913-land-verify/refute-counts-C-08/c08_01_retired_fact.lean, `lake env lean -DmaxHeartbeats=500000`, rc=0, no "declaration uses 'sorry'":
  'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.bit_implies_it_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
  run_cmd: env.find? → ConstantInfo.thmInfo ("OK: ConstantInfo.thmInfo (theorem)").
So every "axiom ... named-but-not-retired ... retirement plan is" sentence in the served paper is false at HEAD. Note the declaration is
namespaced `PhysProof.` (root pins at PhysProof.lean:898-900, 904); C-08 and the paper use the bare name, which is fine as prose.

## F10 (medium for the FIX, REASONED — git) — the fix's paper sentence is factually wrong on two counts
(a) "of the s888 audit": the paper is "Version 0.1 · 2026-05-11" (index.html:126); it contains no "s888" (grep 0 hits); the sentence
    it replaces is a V0.1 claim, four months before s888.
(b) "(then at ItFromBitBridge.lean:359)": axiom line by commit — c2d11ed2a 2026-05-11 (V0.1 HTML lands): 359; 81a9e0062 2026-06-15: 359;
    d6e38ca3e 2026-07-05: 382; e134d1c41 2026-07-26 (paper's LAST edit): 386; 172c7e103 2026-08-01: 387; 02fca950f 2026-08-07 → 45a20ce86: 467.
    ":359" was true only for V0.1's first ~5 weeks and was already stale at the paper's last edit; at s888 (late Aug) the line was 467.
    Pairing "s888" with ":359" writes a new false statement into the correction. The prose lens (F-P2-01) sentence is correct on both counts
    (dates to V0.1, drops the line number) and should be preferred.

## F11 (info, REASONED) — no OTHER instrument flags it either; "unflagged" holds
scripts/papers-coverage-audit.py audits citation/modal/KaTeX coverage, not claims; scripts/check-pillar-links.py reconciles UI prefixes vs
scope_paths; dashboard/src/lib/lean-refs.js resolves names against /api/decl-index for linking only (no staleness signal). The detector
explicitly SKIPS dashboard/src/assets/ (detect-modesty-drift.py:95, "generated/bundled blobs"), so bootstrap-paper.js:5 is never a
detector target — it is regenerated by `node scripts/bundle-bootstrap-paper.js` (exists; NOT wired into any Makefile/deploy target: grep 0 hits),
which reads Papers/bootstrap/index.html. Served live at /bootstrap (dashboard/src/index.js:656) → "published" is fair (V0.1, pillar paper).

## F12 (info, REASONED) — a ready-made retired-name registry exists for a corrected detector
PhysProof.lean carries `assert_axiom_retired` pins (3 at HEAD; :898 names this very declaration). A corrected check can take the retired set
from these pins + LEGACY `_axiom` theorem names, and flag prose that narrates any such name as a live axiom (head noun "axiom" adjacent to the
token, "named-but-not-retired", "retirement plan is", "not yet retired") with no past-tense qualifier in the window. Also a measured scope
note: 109 of 148 names in .axiom-stratification.json lack the `_axiom` suffix (39 have it), so the `*_axiom` token convention the detector
docstring assumes covers a minority of the project's axiom names.

## VERDICT
refuted = false. The claim reproduces (detector 0 hits: RUN A; paper false: F9 kernel + F3/F6 prose; unflagged elsewhere: F11).
But: (1) the paper half duplicates prose F-P2-01/F-P2-03 (F5) and under-counts 5 stale spots as 1 (F6, + dateline :126);
(2) the diagnosis is incomplete — this is a NAME-PRESERVING retirement, and the detector exempts retired-in-place names by design, so
fixing the token shape alone still yields 0 hits (RUN B, F7); (3) the suggested detector fix is self-defeating (F7) and its ledger branch
is empty by construction (F8); (4) the suggested paper sentence contains two new false statements (F10).
Corrected severity: medium (stale published prose + a report-only detector blind spot; no landed statement affected).
