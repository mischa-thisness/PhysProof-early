"""Prepare the narrowly scoped guard/prose migration without editing its owner file."""
from pathlib import Path
import difflib, hashlib, json, re
root=Path(__file__).resolve().parents[2]
meta=Path(__file__).resolve().parent
path=Path('PhysProof/Validation/QuantumSpeedLimitDatumTest.lean')
s=(root/path).read_text();t=s
changes={
'label':'Margolus-Levitin Falsifier Chain — spectral realization test',
'desc':'The empirical implication for the proved Margolus-Levitin action bound. If every value in a measurement interval is realized by the constructed spectral unitary model, the entire interval lies at or above pi*hbar/2. A sub-floor value refutes that realization premise. Existing measurement statements and data remain unchanged.',
'relevance':'Separates the proved quantum speed limit from experimental identification with its model. The formal bound applies to nonnegative spectral probability measures with finite mean energy and vanishing overlap. Identifying a measured system with that model is still an explicit premise.',
'diffRationale':'The two original universally quantified implications are preserved. Strict kernel guards replace obsolete positive pins on the two retired project axioms. No measurement, interval, experimental claim, or theorem body changes.'}
for key,val in changes.items():t=re.sub(r'^'+key+r':.*$',key+': '+val,t,count=1,flags=re.M)
a=t.index('/- PLAIN\n')+len('/- PLAIN\n');b=t.index('\nconfidence:',a)
t=t[:a]+'''The Margolus-Levitin theorem sets a minimum energy-times-time cost for a quantum state to evolve to an orthogonal state under the specified spectral unitary model. This file asks whether a measurement can fit that model. If an interval contains a value below the proved floor, not every value in it can come from such an evolution. The theorem checks the implication; identifying a real experiment with the model remains separate.'''+t[b:]
a=t.index('/-! # Making the Margolus-Levitin axiom refutable in form');b=t.index('**Why the datum stays abstract.**',a)
t=t[:a]+'''/-! # Testing the realization premise of the proved Margolus-Levitin bound

`margolus_levitin_action_lower_bound_axiom` retains its historical name but is now
a theorem of `Axioms.MathLibDebt`. The original action inequality is derived from
an arbitrary nonnegative spectral probability measure with finite first moment.
`ArisesFromOrthogonalizingEvolution` is a definition with actual unitary L²
realizations, including sharp equal two-level witnesses for every positive energy.

A measured action value alone does not identify its experimental system with the
spectral model. The honest empirical implication therefore retains the same premise:

    (∀ x in the datum's interval, some orthogonalizing evolution realizes x)
      → the datum lies at or above π ℏ / 2

A datum dipping below the floor refutes that realization premise. The mathematical
bound is now proved; its applicability to the measured system remains a separate
question about the data, model, energy calibration, and orthogonality condition.

'''+t[b:]
t=t.replace('  premise. Consumes the ML axiom through the Foundations wrapper.','  premise. Uses the proved ML theorem through the Foundations wrapper.')
a=t.index('## Axiom closure');b=t.index('\n-/',a)
t=t[:a]+'''## Kernel closure
The original realization premise and both empirical implication statements are preserved.
The spectral evolution construction and analytic inequality discharge the former
Margolus-Levitin axioms. Strict `assert_pure_kernel` guards replace the historical
positive axiom pins, so any project axiom or admission in this chain fails the build.'''+t[b:]
t=t.replace('/-- **The ML axiom predicts that a realized action datum clears the floor.**','/-- **The proved ML bound implies that a realized action datum clears the floor.**')
t=t.replace('    from the axiom, through `InformationThermodynamics.margolus_levitin_action_lower_bound`.','    from the proved theorem `InformationThermodynamics.margolus_levitin_action_lower_bound`.')
a=t.index('    **Reading the refutation honestly.**');b=t.index(' -/',a)
t=t[:a]+'''    **Reading the refutation honestly.** The conclusion negates the realization
    premise. A measured sub-floor value does not refute the proved mathematical
    theorem; it calls into question whether that experimental value belongs to the
    specified positive-energy unitary model, or whether the measurement and its
    calibration describe the intended evolution.'''+t[b:]
t=t.replace('''-- Positive axiom pins: this chain MUST carry both project axioms, or it is not
-- testing the Margolus-Levitin assumption at all.''','''-- The spectral construction now proves the Margolus-Levitin bound. Keep
-- both original empirical implication statements under strict kernel guards.''')
a=t.index('assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses');b=t.index('end PhysProof',a)
t=t[:a]+'''assert_pure_kernel ml_axiom_predicts_action_datum_in_Ici
assert_pure_kernel ml_falsified_by_sub_threshold_datum
'''+t[b:]
(meta/'qsl-guard-migration-proposed.patch').write_text(''.join(difflib.unified_diff(s.splitlines(True),t.splitlines(True),fromfile='a/'+str(path),tofile='b/'+str(path))))
(meta/'QuantumSpeedLimitDatumReplay.lean').write_text(t)
(meta/'qsl-proposal-hashes.json').write_text(json.dumps({'original_path':str(path),'original_sha256':hashlib.sha256(s.encode()).hexdigest(),'proposed_sha256':hashlib.sha256(t.encode()).hexdigest(),'status':'prepared only; owner file untouched'},indent=2)+'\n')
print('Prepared patch and replay fixture; owner source untouched.')
