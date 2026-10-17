# Positive-gap model and primary-source audit

Codex Casimir local gap worker, 2026-10-17. Primary: Decca et al.,
Measurement of the Casimir force between dissimilar metals, PRL91,050402
(2003), DOI10.1103/PhysRevLett.91.050402,
https://arxiv.org/html/quant-ph/0306136v2.

The exact primary HTML was reopened for this lane and the existing PDF
independently rehashed. The small-angle linear gap is stated at line48;
Eq2 and lines58–60 require high Q, small amplitude and calibration. Line62
states an ideal sphere-plane inverse-cube force. Its derivative/pressure
conversion is a separate operation: an inverse-fourth-power pressure is not
silently treated as the torsional force. Conductivity, roughness and material
response remain separate from the ideal shape. No previous numeric data or
uncertainty is newly authenticated or changed.

The new mathematical force family is F(d)=−γ/d³, supplied as an ideal model;
γ>0 gives attraction under the inherited signed-force convention. The generic
bounds allow any γ through its absolute value. We derive C² regularity only
on d>0, the local first/second derivatives, and |F''(d)|=12|γ|/d⁵. A positive
minimum separation dmin=z−|b|A gives a uniform curvature budget12|γ|/dmin⁵
on the entire closed separation slab. The model is not derived from QFT,
materials or the proximity-force approximation.

Mathlib Taylor.lean:345 already takes local ContDiffOn on the traversed
segment. Endpoint ordinary differentiation is justified by a positive-gap
neighborhood. The new potential identity uses interval integrability from
local torque continuity, rather than assuming global continuity. Integrating
the actual torque remainder gives the explicit potential error
2|γ||b|³|q|³/dmin⁵. The inherited global C² statements remain untouched.

Energy barriers are derived from the same upper-initial/lower-boundary
criterion, and the existing positive-domain local existence and conservation
results construct a moving solution. The control F=−1/d³,z=2,b=I=1,k=51/16
has tangent stiffness3. With A=1/5,q0=v0=1/10, curvature C=1 suffices and the
initial upper estimate121/6000 is below the barrier lower estimate22/375.
All constants are synthetic rational units, not fitted apparatus parameters.

The second example has positive endpoints1 and1/2, but center curvature12
would predict remainder at most3/2 when the actual remainder is11/2. It
falsifies using point curvature as the slab bound. Contact is explicitly
outside GapDomain even though Lean totalizes the inverse-cube expression
there. Neither control proves escape or a new physical contact law.

No global continuation, lifetime bound, periodicity, resonance fit, damping,
pressure conversion, material inference, experimental calibration or uncertainty
coverage is derived. Sixteen inherited source/data/root/toolchain/report files
are preserved bytewise; independent clean replay and hosted CI remain distinct
from local incremental wrapper validation and strict axiom-closure checks.
