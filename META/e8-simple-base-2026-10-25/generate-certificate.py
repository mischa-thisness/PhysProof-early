"""Generate finite witnesses; all properties consumed downstream are checked in Lean."""
from pathlib import Path
simple=[(1,-1,-1,-1,-1,-1,-1,1),(2,2,0,0,0,0,0,0),(-2,2,0,0,0,0,0,0),(0,-2,2,0,0,0,0,0),(0,0,-2,2,0,0,0,0),(0,0,0,-2,2,0,0,0),(0,0,0,0,-2,2,0,0),(0,0,0,0,0,-2,2,0)]
nodes=[simple[0]];coeffs=[(1,0,0,0,0,0,0,0)];lookup={nodes[0]:0}
for x in nodes:
 p=lookup[x]
 for i,s in enumerate(simple):
  dot=sum(a*b for a,b in zip(s,x));assert dot%4==0
  y=tuple(a-dot//4*b for a,b in zip(x,s))
  c=tuple(coeffs[p][j]-(dot//4 if j==i else 0) for j in range(8))
  assert all(sum(c[t]*simple[t][j] for t in range(8))==y[j] for j in range(8))
  if y not in lookup:lookup[y]=len(nodes);nodes.append(y);coeffs.append(c)
assert len(nodes)==240
assert all(all(x>=0 for x in c) or all(x<=0 for x in c) for c in coeffs)
vec=lambda xs:'!['+', '.join(map(str,xs))+']'
blocks='![\n  '+',\n  '.join(vec([vec(c) for c in coeffs[k:k+16]]) for k in range(0,240,16))+']'
source='''import PhysProof.Algebra.LieGroup.E8RootOrbitCertificate

/-!
# Integral simple-root coordinates of the finite E8 roots

This witness table uses the orbit enumeration already proved to exhaust all
240 roots. Lean checks the exact integer reconstruction and the same-sign
property. The Python generator is not part of the trusted proof boundary.
-/

set_option Elab.async false
namespace PhysProof.E8SimpleBaseCertificate
open E8FiniteRoots E8RootOrbitCertificate

'''
source+='def coefficientBlocks : Fin 15 → Fin 16 → (Fin 8 → ℤ) :=\n  '+blocks+'\n\n'
source+='''def coefficient (k : Fin 240) : Fin 8 → ℤ :=
  coefficientBlocks (blockRow k) (blockColumn k)

#check coefficient

theorem reconstruction : ∀ k : Fin 240, ∀ j : Fin 8,
    node k j = ∑ i : Fin 8, coefficient k i * simple i j := by decide +kernel

theorem same_sign : ∀ k : Fin 240,
    (∀ i, 0 ≤ coefficient k i) ∨ (∀ i, coefficient k i ≤ 0) := by decide +kernel

example : coefficient 0 0 = 1 := rfl

assert_pure_kernel reconstruction
assert_pure_kernel same_sign
#print axioms reconstruction
#print axioms same_sign
end PhysProof.E8SimpleBaseCertificate
'''
root=Path(__file__).resolve().parents[2]
(root/'PhysProof/Algebra/LieGroup/E8SimpleBaseCertificate.lean').write_text(source)
print('Generated',len(nodes),'integral coordinate rows; positive',sum(all(x>=0 for x in c) for c in coeffs))
