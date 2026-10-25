"""Produce a finite witness table; Lean checks every property used from it."""
from pathlib import Path
import collections, itertools

simple = [(1,-1,-1,-1,-1,-1,-1,1),(2,2,0,0,0,0,0,0),(-2,2,0,0,0,0,0,0),
          (0,-2,2,0,0,0,0,0),(0,0,-2,2,0,0,0,0),(0,0,0,-2,2,0,0,0),
          (0,0,0,0,-2,2,0,0),(0,0,0,0,0,-2,2,0)]
nodes=[simple[0]]; parents=[0]; generators=[0]; lookup={nodes[0]:0}
for x in nodes:
    p=lookup[x]
    for i,s in enumerate(simple):
        dot=sum(a*b for a,b in zip(s,x)); assert dot%4==0
        y=tuple(a-dot//4*b for a,b in zip(x,s))
        if y not in lookup:
            lookup[y]=len(nodes);nodes.append(y);parents.append(p);generators.append(i)
assert len(nodes)==240
vec=lambda xs:'!['+', '.join(map(str,xs))+']'
blocks=lambda xs:'![\n  '+',\n  '.join(vec(xs[i:i+16]) for i in range(0,240,16))+']'
source='''import PhysProof.Algebra.LieGroup.E8FiniteRoots

/-!
# A checked finite E8 orbit certificate

The table gives 240 distinct doubled integer vectors. Every row after the first
is a specified simple reflection of an earlier row. The generating Python code
is only a witness producer: Lean's kernel checks all three finite assertions.
The later root-system construction derives membership and reflection closure
from those assertions. Blocking into 15 rows of 16 bounds reduction depth.
-/

set_option Elab.async false

namespace PhysProof.E8RootOrbitCertificate
open E8FiniteRoots

'''
source+='def nodeBlocks : Fin 15 → Fin 16 → (Fin 8 → ℤ) :=\n  '+blocks([vec(x) for x in nodes])+'\n\n'
source+='def parentBlocks : Fin 15 → Fin 16 → Fin 240 :=\n  '+blocks(parents)+'\n\n'
source+='def generatorBlocks : Fin 15 → Fin 16 → Fin 8 :=\n  '+blocks(generators)+'\n\n'
source+='''def blockRow (k : Fin 240) : Fin 15 := ⟨k.val / 16, by omega⟩
def blockColumn (k : Fin 240) : Fin 16 := ⟨k.val % 16, Nat.mod_lt _ (by decide)⟩

def node (k : Fin 240) : Fin 8 → ℤ := nodeBlocks (blockRow k) (blockColumn k)
def parent (k : Fin 240) : Fin 240 := parentBlocks (blockRow k) (blockColumn k)
def generator (k : Fin 240) : Fin 8 := generatorBlocks (blockRow k) (blockColumn k)

#check node

theorem node_zero : node 0 = simple 0 := rfl

theorem parent_lt : ∀ k : Fin 240, k ≠ 0 → (parent k).val < k.val := by decide +kernel

theorem node_step : ∀ k : Fin 240, k ≠ 0 →
    node k = reflect (generator k) (node (parent k)) := by decide +kernel

theorem node_injective : Function.Injective node := by decide +kernel

example : node 1 ≠ node 0 := node_injective.ne (by decide)

assert_pure_kernel node_zero
assert_pure_kernel parent_lt
assert_pure_kernel node_step
assert_pure_kernel node_injective
#print axioms node_step
#print axioms node_injective
end PhysProof.E8RootOrbitCertificate
'''
root=Path(__file__).resolve().parents[2]
(root/'PhysProof/Algebra/LieGroup/E8RootOrbitCertificate.lean').write_text(source)
print('Generated',len(nodes),'certificate rows in',len(source.splitlines()),'lines')
