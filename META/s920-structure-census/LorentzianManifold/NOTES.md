# LorentzianManifold census (s920)

Structure: `PhysProof.Pregeometry.LorentzianManifold`
(PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean:117-135).

Fields: `carrier : Type*`, `dim : ℕ`, `causalOrder : carrier → carrier → Prop`,
`volume : Set carrier → ℝ`, plus refl/antisymm/trans of `causalOrder` and
`volume_nonneg`. No topology, no smooth structure, no metric, no time orientation.

Consumers (grep, whole tree): FaithfulEmbedding.lean (hauptvermutung, malament_theorem,
VolumeFaithfulEmbedding, counting/floor/point/spacelikePair witnesses),
Sprinkling.lean (Sprinkling M density + 6 theorems), Targets/PregeometryTarget.lean
(bits_to_geometry_unconditional(_strong), gravity_to_matter_unconditional(_strong),
pregeometry_thesis_unconditional(_strong), grade separations).

## Findings (appended as probes compile)
