# §7 / §10.5 Axiom Inventory (Riemann pillar)

**Pre-drafting task #3 for the Riemann pillar paper.**
Generated session 445, HEAD.

## Methodology

1. Source-of-truth definition of "Riemann-pillar scope":
   `docs/pillar-criteria.json` → `pillars["riemann"]["scope_paths"]`. Canonical
   scope is exactly **one path**:
   * `PhysProof/Targets/RiemannHypothesis.lean`
2. Enumerated all `axiom <name>` declarations in scope with
   `grep -nE "^(private |noncomputable )?axiom |^opaque "`.
3. For each axiom, ran word-bounded `grep -rwn '<name>' PhysProof/ --include='*.lean'`
   and split hits into TOTAL (any file) and RIEMANN-USE (`RiemannHypothesis.lean`).
4. Cross-referenced with `PhysProof.Axioms.mathlibDebtItems` and
   `frontierResearchItems` in `PhysProof/Axioms/MathLibDebt.lean`.
5. Inspected the residue-theorem campaign state via
   `.mathlib-contributions.json` and verified the auto-clearing bug at
   `scripts/release-audit.py:199-214`.

## Part A — Riemann-scope axiom population

### Headline count vs Chapter Plan estimate

| Population | Count |
|------------|-------|
| Riemann-scope axiom declarations at HEAD | **3** |
| Chapter Plan §7/§8 estimate ("1 named axiom + 2 opaque-Prop placeholders") | 3 |
| Delta | 0 — plan and HEAD agree |

The Chapter Plan §7 expectation that the *scope-axiom set should be small*
holds exactly: HEAD declares one Mathlib-debt axiom plus two opaque-Prop
placeholders (each typed via `opaque ... : Prop` + `axiom ....placeholder`).
For headcount purposes the two placeholder pairs count as one axiom each
(the `.placeholder` is the only nontrivial declaration; the `opaque`
defines the empty Prop carrier).

### Full inventory (ordered by total use-count)

| Rank | Axiom | Riemann-use | Total | File:line | Level | Registered |
|------|-------|-------------|-------|-----------|-------|-----------|
| 1 | `berry_keating_operator_existence_axiom` | 13 | 13 | `Targets/RiemannHypothesis.lean:365` | L4 (frontier) | yes — `mathlibDebtItems` |
| 2 | `MontgomeryPairCorrelationHolds.placeholder` | 6 | 6 | `Targets/RiemannHypothesis.lean:653` | L4 (frontier) | yes — `mathlibDebtItems` |
| 2 | `ConnesTraceFormulaHolds.placeholder` | 6 | 6 | `Targets/RiemannHypothesis.lean:681` | L4 (frontier) | yes — `mathlibDebtItems` |

**Cross-pillar confirmation.** The YM pillar's §7 use-count audit
(`Papers/yang-mills/predrafting/03-axiom-use-counts.md`) independently
lists `berry_keating_operator_existence_axiom` as 13 total / 0 YM-uses —
matching the count above and confirming the axiom is structurally isolated
to the Riemann pillar.

### Per-axiom layer + retirement detail

#### 1. `berry_keating_operator_existence_axiom` (Layer 1 + Layer 15)

**Statement.** `BerryKeatingOperatorExistenceProperty` — the named
property unfolds to a six-binder existential: there exists a complete
complex Hilbert space `H`, instance slots (`NormedAddCommGroup`,
`InnerProductSpace ℂ`, `CompleteSpace`), a `BerryKeatingOperator H`
structure, and the universal critical-line decomposition
`∀ (z : NontrivialZetaZero), z.val = 1/2 + i · z.val.im`. The conjunction
of operator existence and critical-line reconstruction is the strongest
form of the Hilbert-Polya conjecture (it implies RH).

**Use distribution.** 13 word-bounded mentions, all in
`Targets/RiemannHypothesis.lean`:
- 1 axiom declaration (line 365)
- 1 witness theorem alias (`berryKeatingOperatorExistenceProperty`, line 389)
- 9 docstring / comment mentions (lines 232, 243, 291, 373, 402, 441, 553, 711)
- 1 `#check @` validation (line 711)
- 1 `assert_no_sorry` guard reference
- 1 `MathLibDebt.lean` registry entry (line 424)

**Charter layer.** Layer 1 (spectral-theory infrastructure) + Layer 15
(Clay-class capstone integration). Per the YM use-count audit row, the
axiom is the Riemann-pillar peer of `constructive_yang_mills_existence_axiom`.

**Iter-15 structural-typing upgrade (s346 Stream D).** Pre-iter-15 the
axiom was a bare six-binder existential and `berryKeatingConjecture_unconditional`
was naked dispatch. Post-iter-15 the axiom concludes the named property;
the unconditional theorem destructures via `obtain` and weakens the
existential by one binder (dropping the critical-line reconstruction
conjunct). The first tactic is `obtain`, not `exact`/`apply`/`refine`
of the axiom — classifier verdict `genuine` under the s247
honest-count discipline. Mirrors iter-12 `StonesBijectionNontrivialProperty`,
iter-13 `BorchersWightmanHKNetProperty`, iter-14 `CubittPerezWolfEncodingProperty`.

**Path β projection surface.** 9 projection theorems
(`criticalLineDecomposition`, `zero_decomposition_at`, `zero_re_eq_half`,
`all_zeros_on_critical_line`, `nonempty_operator`, `spectralBridge_apply`,
`toExistential`, `toNonemptyExistential`, plus the witness alias) form
a stable downstream surface that survives any eventual axiom retirement.

**Retirement plan (charter, in-house).** `MathLibDebt.lean:424-433` names
`PhysProof/Targets/RiemannHypothesis.lean` (EXTEND, +~400 LOC, Layer 1 +
Layer 15) as the target for building the candidate Berry-Keating operator.
Retiring the axiom would not prove RH but would give a Lean witness for
the Hilbert-Polya program in concrete form. Two open mathematical paths:
(a) `H = xp` realisation with correct boundary conditions, (b) Connes'
noncommutative trace formula with full adele construction (requires Mathlib
adeles, not yet present). No timeline — this is the named open Clay-class
question for the pillar.

#### 2. `MontgomeryPairCorrelationHolds.placeholder` (L4 frontier-research)

**Statement.** Inhabits the opaque Prop carrier
`MontgomeryPairCorrelationHolds` (line 652). Used only by the discharge
theorem `montgomeryPairCorrelation` (line 655).

**Bibliographic referent.** Montgomery, *Proc. Symp. Pure Math.* 24 (1973)
181 — pair-correlation function of nontrivial zeros matches GUE
random-matrix prediction.

**Why L4-frontier.** Tagged in `PhysProof.Axioms.frontierResearchItems`
(MathLibDebt.lean:889-894). The full conjecture is open in number theory;
Montgomery proved it for restricted test functions. The placeholder
*will not retire* when Mathlib catches up — it waits on the underlying
mathematical conjecture being either resolved or formalised in a stronger
restricted form. Same caveat as YM §7 anomaly #4 on Pregeometry placeholders.

#### 3. `ConnesTraceFormulaHolds.placeholder` (L4 frontier-research)

**Statement.** Inhabits the opaque Prop carrier `ConnesTraceFormulaHolds`
(line 680). Used only by the discharge theorem `connesTraceFormula`
(line 683).

**Bibliographic referent.** Connes, *Selecta Math.* 5 (1999) 29-106
(arXiv:math/9811068) — noncommutative-geometry approach to RH; zeros as
absorption spectrum on the adele class space.

**Why L4-frontier.** Tagged in `frontierResearchItems` (MathLibDebt.lean:885-889).
Formalising Connes' approach requires adeles, which are not in Mathlib;
the trace formula itself is a research-frontier result. The placeholder
sits at the same epistemic level as `MontgomeryPairCorrelationHolds` —
both wait on physics / mathematics, not on Mathlib upstreaming.

### Riemann-scope summary stats

* **Total Riemann-pillar axioms: 3.** (One named Mathlib-debt axiom, two
  opaque-Prop placeholders.)
* **All three at L4 (frontier-research).** None at L2 (mathlib-debt with
  short retirement) or L3 (named-referent infrastructure).
* **All three registered** in `mathlibDebtItems` / `frontierResearchItems`.
* **No `private` auxiliaries.** No vestigial instance axioms. No L5
  unnamed placeholders.
* **Cross-pillar visibility.** The Berry-Keating axiom is the Riemann-side
  peer of `constructive_yang_mills_existence_axiom` (YM) and
  `cubitt_perez_wolf_encoding` (Bootstrap) — three Clay-class named-open
  axioms, one per pillar.

The pillar is structurally **lighter than YM** (50 scope axioms) and
*lighter than GUP* (11 scope axioms) and *lighter than Bootstrap*
(5 extended-scope axioms). This matches the Chapter Plan §7 expectation
(*"the Riemann pillar's scope-axiom set is smaller"*) and confirms the
*"no top-10 spotlight"* decision: three axioms, one short paragraph each.

## Part B — §10.5 residue-theorem campaign (Track A)

### Campaign membership

`pillar-criteria.json` → `pillars.riemann.blockers` declares three
named infrastructure blockers:

| # | Blocker | Kind | Action |
|---|---------|------|--------|
| 1 | `residue_theorem` | `mathlib_pr_series` | multi-PR upstream campaign: Cauchy integral formula, singularities classification, residue formula, argument principle, Rouché's theorem |
| 2 | `riemann_zeta_specialization` | `infrastructure` | RZ as specialization of Mathlib's Hurwitz zeta + functional equation |
| 3 | `berry_keating_spectral_bridge` | `infrastructure` | connect PhysProof PVM stack to RH spectral formulation |

The five named Chapter Plan §10.5 sub-targets (Cauchy / singularities /
residues / argument principle / Rouché) are collapsed in
`.mathlib-contributions.json` into a **single ledger entry** named
`residue_theorem` rather than five separate PRs. This is honest to the
"multi-PR series" framing of blocker #1 but it understates the v4.0.0
exit criterion: one ledger entry counts as one filed PR toward the ≥ 3
target, not five.

### Per-entry state at HEAD

| Ledger entry | PR URL | Status | Linked axioms | Created |
|--------------|--------|--------|---------------|---------|
| `residue_theorem` | `https://github.com/leanprover-community/mathlib4/pull/PENDING-DRAFT-SERIES` | **drafted** | `residue_theorem` | 2026-04-28 |
| `riemann_zeta_specialization` | `https://github.com/PhysProof/PhysProof/issues/PENDING-INFRA` | **drafted** | `riemann_zeta_specialization` | 2026-04-28 |
| `berry_keating_spectral_bridge` | `https://github.com/PhysProof/PhysProof/issues/PENDING-INFRA` | **drafted** | `berry_keating_spectral_bridge` | 2026-04-28 |

### Campaign aggregate

| State | Count (Riemann-pillar entries) |
|-------|-------------------------------|
| **drafted** | 3 |
| **filed** | 0 |
| **in-review** | 0 |
| **merged** | 0 |
| **closed** / **rejected** | 0 |

**Zero PRs filed against the v4.0.0 ≥ 3-PR exit criterion** (line 286 of
`release-audit.py` filters by `status ∈ {filed, in-review, merged}`). The
campaign is *committed-to and visibly drafted* but not *active upstream*.
Mirrors `[INSIGHT: §10.5_state_honesty]` from the Chapter Plan exactly.

**Project-wide ledger (for comparison).** `.mathlib-contributions.json`
has 9 total entries (across all pillars); all 9 are `drafted`; 0 filed.
The v4.0.0 release-audit exit criterion is unmet at the project level,
not just at the Riemann level.

### GUP-discovered tracker bug (verified to affect Riemann)

The GUP pillar predrafting (`Papers/gup/predrafting/01-reproducibility-audit.md`
lines 51, 58, 81, 88) flagged a bug in `scripts/release-audit.py:199-214`:
per-pillar `--pillar` audits treat `kind: mathlib_pr_series` and
`kind: infrastructure` blockers as cleared whenever the blocker `name`
appears in `.mathlib-contributions.json` **with no status filter**, while
the v4.0.0 release-gate at line 286 correctly requires
`status ∈ {filed, in-review, merged}`.

**The bug affects the Riemann pillar identically.** All three Riemann
blockers (`residue_theorem`, `riemann_zeta_specialization`,
`berry_keating_spectral_bridge`) are `drafted` ledger entries and
auto-clear under the per-pillar audit:

```
$ python3 scripts/release-audit.py --pillar riemann --json
{
  "pillar": "riemann",
  "name": "Pillar 4 — Riemann Hypothesis",
  "verdict": "SHAPED",
  "blockers": [],
  "blocker_count": 0,
  ...
}
```

Yet the v4.0.0 release-gate correctly flags zero filed PRs against the
≥ 3 target:

```
$ python3 scripts/release-audit.py --version 4.0.0 --json
... "verdict": "BLOCKED" ... mathlib upstream: 0 / 3 filed
```

The per-pillar `SHAPED` verdict is **wrong** at HEAD for Riemann (same
diagnosis as GUP). The Chapter Plan §10/§10.5 narrative ("the campaign
is *committed-to* but not *complete*") depends on the per-pillar verdict
being `BLOCKED-with-drafted-retirements` — or, at minimum, on the verdict
output not being read as a contradiction of the §10.5 prose.

**Fix paths (per GUP's analysis).** Three options:

* **(a) Tighten** `release-audit.py:199-214` to require
  `status ∈ {filed, in-review, merged}` — matches the v4.0.0 gate. Best
  fidelity to the *"drafted ≠ cleared"* policy. The Riemann §10.5
  thesis depends on this.
* **(b) Leave audit logic, adjust narrative.** §10/§10.5 acknowledges
  the per-pillar SHAPED-with-drafted-retirements verdict and explains
  the auto-clear. Honest but awkward.
* **(c) Reclassify** the three blockers in `pillar-criteria.json` from
  `infrastructure`/`mathlib_pr_series` to `axiom_class` so they
  re-engage path-inference rather than ledger-matching.

**Recommendation for Riemann (matching GUP recommendation).** Option (a).
The bug should be fixed before the Riemann paper draft is finalised
because the paper's §10.5 thesis ("0 PRs filed against ≥ 3 exit criterion")
cannot survive a `SHAPED` per-pillar verdict at the cited commit.

## §10.5 readiness verdict

**Drafted: yes. Verified: yes. Ready: not quite.**

The Riemann-pillar §10.5 has the full narrative materials in place — three
drafted ledger entries, named PR URLs (two `PENDING-DRAFT` Mathlib slots
+ two `PENDING-INFRA` PhysProof issue slots), and the s397 charter framing
(*"upstreaming is a possible side-effect, not the retirement plan"*) —
but **§10.5 cannot yet honestly claim the audit script reproduces the
paper's verdict** because the GUP-discovered bug causes the per-pillar
audit to print `SHAPED / 0 blockers` while the paper text says
"residue-theorem campaign in upstream-pending state."

**Blocker for §10.5:** apply the GUP fix path (a) — tighten the per-pillar
audit to require `status ∈ {filed, in-review, merged}` — *before* citing a
specific commit hash in the paper. This is a 5-line change in
`release-audit.py` and a one-line policy commitment.

Once fixed, `release-audit.py --pillar riemann` will return:

```
Verdict: BLOCKED
Blockers (3):
  [mathlib_pr_series]  residue_theorem  (status=drafted; ledger entry, no filed PR)
  [infrastructure]     riemann_zeta_specialization
  [infrastructure]     berry_keating_spectral_bridge
```

which is exactly the verdict the Chapter Plan §10.5 narrative requires.

## Anomalies

1. **Per-pillar audit auto-clears drafted blockers.** Same root cause as
   GUP (see Part B). Must be fixed before §10.5 cites a commit hash.
2. **The `residue_theorem` ledger entry collapses five Chapter Plan §10.5
   sub-targets** (Cauchy / singularities / residues / argument principle /
   Rouché) into one entry. This is honest to the *"multi-PR series"*
   framing but it means a single merged ledger entry would count as one
   PR toward the ≥ 3 exit criterion, not five. The exit criterion is more
   demanding than the ledger suggests. §10.5 should clarify.
3. **Two of the three blockers are `infrastructure` (not Mathlib).** The
   `riemann_zeta_specialization` and `berry_keating_spectral_bridge`
   blockers point at PhysProof-internal issue tracker stubs
   (`PENDING-INFRA`), not Mathlib PRs. They are in-house construction
   targets per the s397 charter, not upstream contributions. The Chapter
   Plan §10.5 framing as a *"Mathlib upstream campaign"* only strictly
   applies to blocker #1. §10.5 should distinguish: one upstream PR
   series + two in-house infrastructure builds.
4. **Zero `frontier-research` warning needed for the campaign.** All three
   campaign entries point at concrete engineering work (PR drafts,
   issue stubs). None is a research-frontier conjecture — that is the
   role of the two L4 placeholders in Part A. §10.5 stays cleanly inside
   the *engineering-open* register.
5. **Cross-pillar ledger overlap.** The full ledger contains 9 entries
   spanning four pillars; only 3 are Riemann-pillar. The other six
   (weighted_stepFun, spectral_theorem, higgs, beta_function, noSmallSubgroups,
   berry_keating_spectral_bridge) are YM / GUP / Riemann targets. §10.5
   should cite the **Riemann-specific subset** explicitly (3 of 9 entries)
   so the reader is not asked to infer the lens.
6. **The Chapter Plan §10.5 sub-part 3 ("Current state, honestly") is
   accurate** as written: 0 PRs filed against ≥ 3. This audit confirms
   the underlying numbers; only the per-pillar verdict-output bug
   risks contradicting the prose.

## Summary stats for §7 / §8 / §10.5

**Part A (§7 / §8):**

* **Total Riemann-pillar axioms (scope-strict): 3.**
* **L4 frontier-research: 3** (Berry-Keating + 2 placeholders).
* **L2 mathlib-debt: 0** (the Berry-Keating axiom is L4-frontier per
  stratification, *not* L2-debt — a notable difference from YM Layer-1
  spectral axioms).
* **L5 placeholder: 0.**
* **Private auxiliaries: 0.**
* **Charter layer distribution:** Layer 1 + Layer 15 (Berry-Keating);
  Layer L4-frontier-research (Montgomery, Connes).

**Part B (§10.5):**

* **Total Riemann-pillar campaign entries: 3.**
* **Drafted: 3.** Filed: 0. In-review: 0. Merged: 0.
* **Project-wide ledger: 9 entries, all drafted, 0 filed.**
* **v4.0.0 release-gate verdict: BLOCKED** (0 / 3 filed PRs).
* **Per-pillar audit verdict: SHAPED (buggy auto-clear).**

The paper §7 / §8 spotlight should lead with
**`berry_keating_operator_existence_axiom` (×13 total uses, the Riemann
peer of the YM Clay axiom)** as the figure-of-merit, the iter-15
structural-typing upgrade as the §8 set-piece, and the two
opaque-Prop placeholders as out-of-scope frontier-research items
acknowledged with named referents.

The paper §10.5 treatment must (a) cite the per-pillar audit bug-fix
as a precondition for HEAD-pinning, and (b) clarify the ledger's
1-entry-per-series collapse so the ≥ 3-PR exit criterion is not
mis-counted as 1.
