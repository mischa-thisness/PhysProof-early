# s920 structure census — `EntropyVector` (PhysProof/Targets/HolographicEntropyCone.lean:128)

```lean
structure EntropyVector (ι : Type*) [DecidableEq ι] where
  S : Finset ι → ℝ
  nonneg : ∀ A, 0 ≤ S A
  empty : S ∅ = 0
```

Docstring (l.125-127): "An entropy assignment on subsystems indexed by `ι`: a nonnegative set
function vanishing on the empty subsystem. (Real entropies of quantum states are exactly the
vectors realizable this way.)"

Literature object: an n-party entropy vector is a point of R^(2^n - 1) (one coordinate per
nonempty subset). The *quantum* entropy cone is the closure of the vectors realized by density
operators (Pippenger 2003; Lieb-Ruskai SSA); the *holographic* entropy cone (Bao, Nezami, Ooguri,
Stoica, Sully, Walter 2015, arXiv:1505.07839) is the cone of RT/min-cut vectors, with an implicit
purifier: for n <= 4 regions it is cut out by all instances of SA and MMI on the n regions PLUS
the purifier, the purifier-SA instances being exactly Araki-Lieb.

So `EntropyVector ι` as typed is the AMBIENT nonnegative orthant {S : 2^ι -> R_{>=0}, S ∅ = 0},
not the quantum cone and not the holographic cone. That is a legitimate choice for a carrier type
(the cones are then predicates on it) — the question is whether the fields and the predicates
built on it carry the content the docstrings advertise.

Consumers (grep, s920): none outside the defining file (only PhysProof.lean imports the module).
In-file: mutualInfo, Subadditivity, StrongSubadditivity, ArakiLieb, MonogamyMI, IsHolographic,
the SA/SSA bridges, cardModel, add/smul + conic closure, tripartiteInfo, cutEntropyVector,
ghzModel, mmi_independent_of_sa_ssa.

## Findings log (appended as probes land)

### P1_structure.lean — exit 0, no sorryAx (axioms: propext, Classical.choice, Quot.sound)
- Q1 NOT UNINHABITED: `zeroEV ι : EntropyVector ι` at every ι (also library's `cardModel ι`,
  `cutEntropyVector G`, `ghzModel`).
- Q2 NOT A SUBSINGLETON: `ev_not_subsingleton` — zeroEV ≠ cardModel at any `i : ι`;
  `smul_cardModel_injective` — c ↦ c • cardModel is injective, so a continuum of inhabitants.
- Q3 BOTH PROP FIELDS CONSTRAIN: `empty_field_constrains` (const-1 is excluded),
  `nonneg_field_constrains` (a ∅-vanishing function negative elsewhere is excluded, ι nonempty).
  Neither field is stated over a junk domain: `Finset ι` is exactly the set of subsystems, and
  S ∅ = 0, S ≥ 0 are true of von Neumann entropy.
- Only degenerate parameter: `subsingleton_of_isEmpty` — ι empty ⇒ only subsystem is ∅ ⇒
  subsingleton. Physically correct (no parties); never instantiated in the library.
