"""Compare the non-comment Lean token stream of two files (nesting-aware block comments,
line comments, string literals). Usage: python3 strip_lean.py ORIGINAL EDITED"""
import sys, re
def strip(src):
    out=[]; i=0; n=len(src); depth=0
    while i<n:
        if depth==0 and src.startswith('--',i):
            j=src.find('\n',i); i = n if j<0 else j; continue
        if src.startswith('/-',i):
            depth+=1; i+=2; continue
        if depth>0 and src.startswith('-/',i):
            depth-=1; i+=2; continue
        if depth>0: i+=1; continue
        if src[i]=='"':
            j=i+1
            while j<n and src[j]!='"':
                if src[j]=='\\': j+=1
                j+=1
            out.append(src[i:j+1]); i=j+1; continue
        out.append(src[i]); i+=1
    if depth!=0: raise SystemExit(f'UNBALANCED block comments, depth={depth}')
    return re.sub(r'\s+',' ',''.join(out)).strip()
a=strip(open(sys.argv[1]).read()); b=strip(open(sys.argv[2]).read())
print('CODE IDENTICAL' if a==b else 'CODE DIFFERS')
if a!=b:
    import difflib
    for k,(x,y) in enumerate(zip(a.split(' '),b.split(' '))):
        if x!=y: print('first diff token',k,repr(x),repr(y)); break
