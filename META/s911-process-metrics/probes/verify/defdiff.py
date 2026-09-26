import subprocess,re,difflib
B=subprocess.check_output(['git','rev-list','-1','--before=2026-09-17T00:00','HEAD'],text=True).strip()
print('base',B)
def ext(txt,name):
  lines=txt.split('\n')
  for i,l in enumerate(lines):
    if re.match(r'\s*structure\s+'+name+r'\b',l):
      out=[l]
      for m in lines[i+1:]:
        if m.strip()=='': break
        out.append(m)
      return out
for f,n in [('PhysProof/Targets/RiemannHypothesis.lean','NontrivialZetaZero'),('PhysProof/Axioms/MathLibDebt.lean','OrthogonalizingEvolution')]:
  old=ext(subprocess.check_output(['git','show',f'{B}:{f}'],text=True),n)
  new=ext(open(f).read(),n)
  print('==',n,'IDENTICAL' if old==new else 'CHANGED')
  print('\n'.join(difflib.unified_diff(old,new,lineterm='')))
  print('\n'.join(new))
