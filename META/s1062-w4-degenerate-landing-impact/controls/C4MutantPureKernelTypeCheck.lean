import «META».«s1062-w4-degenerate-landing-impact».LandingImpactCensus

/-!
# Control C4, mutant (must fail): `assert_pure_kernel` on a landed `typeCheck_sound`

`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §1 drafts landing each witness "as an
in-tree theorem and pin it with `assert_pure_kernel`", naming `typeCheck_sound_free` among
them. `RealTwins.typeCheckSoundLanded` proves `typeCheck_sound`'s exact type the way that
witness does. The guard must fail on it: the statement names `HasType`, which is built on the
project axiom `PhysProof.Metatheory.IsDefEq`, so every proof of this type rests on that axiom.
The passing twin is the `assert_pure_kernel` line on `RealTwins.osHamiltonianLanded` in
`LandingImpactCensus.lean`.
-/

assert_pure_kernel PhysProofMeta.DegenerateLandingImpact.RealTwins.typeCheckSoundLanded
