import sys; sys.path.insert(0, '.')
from lexmask import mask
src = '''/-- doc @[stacks 0001] sorry /- nested -/ still -/
theorem foo : f '' s = "a -- b \\" sorry" := by -- sorry here
  exact h' 'x' '\\'' -- c
@[stacks 00DS "part (1)", simp] theorem bar := sorry
'''
a,b,c = mask(src)
assert len(a)==len(src)==len(b)==len(c)
print(a); print('---'); print(b); print('---'); print(c)
