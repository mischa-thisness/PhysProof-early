import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
open PhysProof.Constructive
-- Post-repair check, run by the orchestrator.
-- 1. The structure is now INHABITED (this is what failed before).
#check @PhysProof.Constructive.finiteVolumeSchwingerFamily_nonempty
#print axioms PhysProof.Constructive.finiteVolumeSchwingerFamily_nonempty
-- 2. The false field is GONE: this must now be an error if uncommented.
--    (checked by absence below instead)
#check @PhysProof.Constructive.FiniteVolumeSchwingerFamily.schwingerAtVolume
-- 3. A headline theorem over the family is now non-vacuous: we can instantiate it.
#check @PhysProof.Constructive.thermodynamic_limit_exists
example (d : ℕ) : FiniteVolumeSchwingerFamily d := trivialFiniteVolumeFamily d
