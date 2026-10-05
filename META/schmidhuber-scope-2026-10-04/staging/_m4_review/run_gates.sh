#!/bin/bash
# Read-only gate runs over a root holding only the staged CuriosityRewards module.
cd /home/mischa/projects/PhysProof
W=META/schmidhuber-scope-2026-10-04/staging/_m4_review
G=$W/gateroot
F=$G/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean
echo "== construction-tautology"; python3 scripts/detect-construction-tautology.py --root $G/PhysProof --summary 2>&1 | tail -3
python3 scripts/detect-construction-tautology.py --root $G/PhysProof --json 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); fs=d.get('findings',d if isinstance(d,list) else []); [print('  ',f.get('name'),f.get('kind') or f.get('class'),f.get('severity'),'disclosed' if f.get('disclosed') else 'UNDISCLOSED') for f in fs]" 2>&1 | head -20
echo "== degenerate-witness"; python3 scripts/detect-degenerate-witness.py --root $G/PhysProof --summary 2>&1 | tail -3
echo "== name-claim"; python3 scripts/lint-name-claim.py --root $G/PhysProof --summary 2>&1 | tail -3
python3 scripts/lint-name-claim.py --root $G/PhysProof 2>&1 | grep -iE "high|medium|info" | head -20
echo "== tautology-audit"; python3 scripts/tautology-audit.py --file $F 2>&1 | tail -8
echo "== conditional-form"; python3 scripts/detect-conditional-form.py --root $G/PhysProof --summary 2>&1 | tail -3
echo "== exfalso"; python3 scripts/detect-exfalso-vacuous.py --root $G/PhysProof --summary 2>&1 | tail -3
echo "== module-header"; python3 scripts/check-module-header.py --dir $G/PhysProof --json $W/module_header.json 2>&1 | tail -12
echo "== dashboard-yaml-lint (cwd = gateroot, this file only)"; (cd $G && bash /home/mischa/projects/PhysProof/scripts/dashboard-yaml-lint.sh 2>&1 | tail -6)
echo "== dashboard-yaml-lint (cwd = staging, all staged files)"; (cd /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/staging && bash /home/mischa/projects/PhysProof/scripts/dashboard-yaml-lint.sh 2>&1 | tail -6)
