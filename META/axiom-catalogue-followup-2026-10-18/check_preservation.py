from pathlib import Path
import subprocess, json, hashlib, re
BASE = 'fce306c36a8d270bce3a42556088bc33bd95f6c7'
OWNED = ['PhysProof/Axioms/MathLibDebt.lean', 'PhysProof/Util/AxiomCarriers.lean']

def code_without_comments(s):
    """Drop nested comments, preserve all code/string bytes, normalize interline whitespace."""
    out=[]; i=0; depth=0; string=False
    while i < len(s):
        if depth:
            if s.startswith('/-',i): depth+=1; i+=2
            elif s.startswith('-/',i): depth-=1; i+=2
            else: i+=1
        elif string:
            out.append(s[i])
            if s[i]=='\\' and i+1<len(s): out.append(s[i+1]); i+=2; continue
            if s[i]=='"': string=False
            i+=1
        elif s.startswith('/-',i): depth=1; out.append(' '); i+=2
        elif s.startswith('--',i):
            j=s.find('\n',i); i=len(s) if j<0 else j; out.append(' ')
        else:
            if s[i]=='"': string=True
            out.append(s[i]); i+=1
    assert depth==0 and not string
    raw = ''.join(out)
    strings = re.findall(r'"(?:\\.|[^"\\])*"', raw, flags=re.S)
    return (' '.join(raw.split()), strings)

result={}
for path in OWNED:
    before=subprocess.check_output(['git','show',BASE+':'+path],text=True)
    after=Path(path).read_text()
    assert code_without_comments(before)==code_without_comments(after),path
    result[path]={'code_and_registry_strings_unchanged':True,
      'source_sha256':hashlib.sha256(Path(path).read_bytes()).hexdigest()}
historical='META/sturm-interlace-s906/probe_retired_negcontrol4.lean'
old=subprocess.check_output(['git','show',BASE+':'+historical])
assert old==Path(historical).read_bytes()
result[historical]={'byte_identical':True,'sha256':hashlib.sha256(old).hexdigest()}
print(json.dumps(result,indent=2))
