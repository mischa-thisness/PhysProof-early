#!/usr/bin/env python3
"""Exact arithmetic saddle certificate for the public three-hole prompt.

Rows: z (initially target a random nonself hole), y (initially self;
then target the hole other than self and the opponent's observed shot),
x (initially self; then target the opponent's observed shot).
Columns after surviving: q target opponent's previous shot; r target other
nonself hole; t target self. An informed player always targets the opponent.
Rows y/x give the opponent a win when their third shot misses; this is a
valid lower bound, and the stated minimizing column mixture makes it exact.
"""
from fractions import Fraction as F
from pathlib import Path
import hashlib,json
import numpy as np
from scipy.optimize import linprog

A=[[F(1),F(1,2),F(1)],[F(0),F(1),F(0)],[F(0),F(0),F(1)]]
p=[F(2,3),F(1,3),F(0)];q=[F(1,3),F(2,3),F(0)]
cols=[sum(p[i]*A[i][j] for i in range(3)) for j in range(3)]
rows=[sum(A[i][j]*q[j] for j in range(3)) for i in range(3)]
assert min(cols)==max(rows)==F(2,3)
# An independently executed finite LP locates the same game value.
a=np.asarray(A,dtype=float)
lo=linprog([0,0,0,-1],A_ub=np.column_stack([-a.T,np.ones(3)]),b_ub=np.zeros(3),A_eq=[[1,1,1,0]],b_eq=[1],bounds=[(0,None)]*3+[(None,None)],method='highs')
hi=linprog([0,0,0,1],A_ub=np.column_stack([a,-np.ones(3)]),b_ub=np.zeros(3),A_eq=[[1,1,1,0]],b_eq=[1],bounds=[(0,None)]*3+[(None,None)],method='highs')
assert lo.success and hi.success
result={'schema_version':1,'author':'Codex / GPT-6-Astra','task':'three-hole-minimax','paper_problem':'A.2.4','source':'https://arxiv.org/html/2610.16733v1#A1.SS2.SSS4','evidence_grade':'analytical game-theoretic certificate and independent LP, not Lean theorem or official grading','script_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),'assumption':'Symmetric ignorance: conditional on own hole, opponent is equally likely in either other hole; positions remain fixed.','matrix':[[str(v) for v in r] for r in A],'row_mix':[str(v) for v in p],'column_mix':[str(v) for v in q],'payoff_against_each_column':[str(v) for v in cols],'payoff_of_each_row_against_column_mix':[str(v) for v in rows],'value':['2/3','1/3'],'linear_program':{'maximin':lo.x.tolist(),'minimax':hi.x.tolist()},'P1_strategy':'First shot uniformly among all three holes. If a nonself shot missed, next target the known opponent. If the first shot was self and the second shot missed, target the hole other than own and the second shot.','P2_strategy':'After surviving the first shot at h, target h with probability 1/3 and the other nonself hole with probability 2/3. If that misses, the opponent location is known; target it on the next turn if necessary.','scope':'Exact lower/upper certificates establish 2/3 under the stated prior even against arbitrary history-dependent strategies: P2 upper bound depends only on first two moves; P1 lower bound conservatively awards every unresolved continuation to P2.'}
Path(__file__).with_name('threehole-results.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'value':result['value'],'exact_certificate':True,'LP_maximin':float(lo.x[-1]),'LP_minimax':float(hi.x[-1])}))
