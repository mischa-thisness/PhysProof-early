# s920 structure census — PolymerModel

Structure: `PhysProof.ClusterExpansion.PolymerModel (γ) [PolymerType γ]`
(PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:238).
Fields: `incompatible : γ → γ → Prop`, `incomp_symm`, `incomp_irrefl : ∀ p, ¬ incompatible p p`,
`activity : γ → ℝ`.

Literature object (Kotecký–Preiss 1986, CMP 103 §2, which the docstring cites): a countable set of
polymers with a REFLEXIVE, symmetric incompatibility relation and (complex) activities. KP condition:
∑_{γ' ≁ γ} |z(γ')| e^{a(γ')} ≤ a(γ), the sum running over γ' = γ too (reflexivity). The module's own
lattice instantiation ("incompatible iff they share a link or plaquette") is reflexive as well.
Loopless-graph presentations (Scott–Sokal, Fernández–Procacci) keep the relation irreflexive but then
sum the KP condition over the CLOSED neighbourhood {γ} ∪ Γ(γ).

## Findings (appended as probes compile)
