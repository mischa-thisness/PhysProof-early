# Materials and technology glossary addendum

The separately published `From Proof to Prototype` guide was read in full from `Papers/materials-technology/paper.md` and `content.json`, then compared with the 604-entry glossary. The incoming publication at `b549aedc1b7bbcc47613772c88e6f743178a30b4` added `josephson-metrology`; this audit normalized that entry and added six central concepts after the coordinator merged the publication.

The reviewed incoming entry now has explicit matching forms and review scope. Its Cooper-pair charge, phase–flux coupling and phase law remain model inputs. The chosen 10 GHz Shapiro-step example remains a calculation, not a historical measurement. An unsupported numerical analogy-fidelity score was removed. Generic “Josephson relation” retains its existing `josephson-effect` owner, avoiding competing tooltip destinations.

The six additions are:

- `entanglement-area-law`: boundary entropy scaling, separate from Wilson-loop area laws, a general gap-only theorem, and an efficient simulation guarantee.
- `circuit-boundary-budget`: the actual circuit-prepared state, crossing-gate count and per-edge use bound, with natural-log entropy units. A per-edge use bound is not presented as parallel circuit depth.
- `quantum-product-state`: product versus separable mixed states, and why the pure computational-basis preparation premise matters.
- `dirichlet-mode`: the homogeneous boundary-value problem and wavenumber floor, with the dispersion relation needed for a frequency or energy prediction.
- `uncertainty-multiplier`: deterministic scaling of recorded intervals and the particular ten-record CHSH threshold, without a confidence-level or independence claim.
- `survival-probability`: squared initial-state overlap and the bounded, time-independent, unitary model, separate from decoherence time and device lifetime.

Relevant definitions and theorem statements were inspected directly in `GridCircuitBoundary.lean`, `GridEdgeCircuit.lean`, `GridProductGround.lean`, `GridAreaLaw.lean`, `CHSHPrediction.lean`, `DirichletBox.lean`, `HilbertSpaceQM.lean`, and `JosephsonRelation.lean`. These files matched the publication revision. The `uniform_area_law_unconditional` target still contains `sorry`; the new entry preserves that distinction. This source comparison was not a fresh kernel replay or independent experimental verification.

External comparisons used the [NIST Josephson metrology publication](https://www.nist.gov/publications/application-josephson-effect-electrical-metrology), the [Eisert–Cramer–Plenio area-law review](https://arxiv.org/abs/0808.3773), and [Ge–Eisert on limitations of efficient area-law descriptions](https://arxiv.org/abs/1411.2995). The inspected publication records support the metrology application and the distinction between an entropy area law and efficient state descriptions; the project-specific formulas and scope were compared with the local declarations.

`entry-additions.json` records the six additions; `josephson-metrology-reviewed.json` records the incoming replacement. `coverage-map-addendum.json` supplies the paper's 27 required concept IDs and source-domain additions. The existing `consistent-with` entry gained the precise prose form “interval containment.” Historical documents and the new paper itself were not rewritten by this glossary audit.

At source freeze, the canonical catalog contained **611 entries**, all with editorial records; **107 source-review records** and **504 entries pending deeper source verification**. The structural entry audit reported zero errors, and all 28 glossary-coverage regression tests passed. Broader generation, browser checks, coverage-map integration and publication remain the coordinator's responsibility.
