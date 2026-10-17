"""Bind the scientific claim mapping to current source bytes and declaration lines."""
from pathlib import Path
import hashlib,json
m=Path(__file__).resolve().parent
th='PhysProof/Physics/CondensedMatter/TorsionalFiniteMotion.lean'
br='PhysProof/Validation/CondensedMatter/CasimirFiniteMotionBridge.lean'
claims=[
(th,'force_remainder_bound','Sharp C*h^2/2 Taylor remainder derived from an interior second derivative.','Global C2 force and nonnegative second-derivative bound throughout the closed excursion.','Scalar mathematics; no laboratory envelope is certified.'),
(th,'torque_remainder_identity','Exact torque residual is -b times the actual force remainder.','Balanced torque definition with signed linear geometry z-b*x.','No motion equation, frequency or material law.'),
(th,'torque_remainder_bound','Torque deviation from tangent spring is bounded by C*abs(b)^3*x^2/2.','Same C2 force and whole-excursion curvature bound.','Finite force composition within the supplied lever geometry.'),
(th,'secant_gradient_identity','Torque-derived gradient equals the actual force secant.','Nonzero b and x.','Operational torque readout; distinct from fitted resonance.'),
(th,'secant_gradient_error_bound','Secant differs from the tangent derivative by at most C*abs(b*x)/2.','C2, curvature envelope, nonzero lever and displacement; absolute denominator strictly positive.','Deterministic bound, not a confidence level.'),
(th,'quadratic_sharpness','Quadratic forces attain the Taylor bound for every excursion.','Explicit polynomial, with derivative and curvature independently derived.','Synthetic mathematical witness.'),
(th,'quadratic_symmetric','Symmetric secant cancels exactly the quadratic curvature term.','Explicit quadratic family and nonzero h.','No general higher-order symmetric-secant estimate.'),
(th,'point_derivative_insufficient','Same center value and derivative coexist with arbitrarily large unit-excursion remainder.','M nonnegative; polynomial curvature 2*(M+1).','Falsifies a bound inferred from only a point derivative.'),
(br,'amplitude_gradient_bound','Amplitude ceiling A gives secant-gradient radius C*b*A/2.','Positive lever, nonzero x, abs(x)<=A, same actual-excursion curvature envelope.','Force/secant inference, not nonlinear period inference.'),
(br,'tangent_gradient_interval','Tangent derivative belongs to the interval centered on torque-derived gradient.','Same amplitude and curvature assumptions.','No measurement-row changes or empirical tolerance authentication.'),
(br,'finite_motion_populated','Nonzero motion and curvature attain error 1/10 with positive tangent stiffness.','Explicit synthetic quadratic, k=4, b=1, x=1/10.','Not laboratory quantities.'),
(br,'opposite_excursion_control','Opposite excursions have opposite bias; a symmetric secant cancels this quadratic bias.','Synthetic populated normalized algebraic inputs.','Illustrates why readout protocol matters.'),
(br,'zero_amplitude_control','Zero amplitude total division returns zero although center slope is one.','Explicit polynomial at x=0.','Falsifies dropping nonzero displacement.'),
(br,'zero_lever_control','Zero lever removes the force contribution while total division returns zero.','Explicit polynomial at b=0.','Falsifies interpreting zero-lever quotient as a slope measurement.')]
rows=[]
for path,name,claim,assumptions,scope in claims:
 text=Path(path).read_text();line=next(i for i,s in enumerate(text.splitlines(),1) if s.startswith('theorem '+name+' '))
 rows.append({'path':path,'theorem':name,'line':line,'source_sha256':hashlib.sha256(text.encode()).hexdigest(),'derived_assertion':claim,'assumptions':assumptions,'scope':scope})
r={'dependency_commit':'e76c7643cae0e37f63fb7825da4b9fc24dcbb730','primary_url':'https://arxiv.org/html/quant-ph/0306136v2','primary_locators':'Geometry before Eq.1; Eq.2 and high-Q/small-amplitude/calibration paragraph. Model correspondence only.','entries':rows}
(m/'claim-ledger.json').write_text(json.dumps(r,indent=2)+'\n')
print('bound',len(rows),'claims')
