"""Mutation harness for scripts/lean-check-file.sh: applies five mutants in turn, runs
tests/test-lean-check-file.py on each, prints which tests fail, and restores the script.
Run from the repository root: python3 META/claude-lean-check-file-lakefile-options-2026-11-16/mutate-script.py
"""
import subprocess, re, sys, json
p='scripts/lean-check-file.sh'
orig=open(p).read()
mutants={
 'M1 weak.-prefixed options dropped (the session-1061 wrapper bug)':
   ('        else:\n            add(name, value)', '        elif not name.startswith("weak."):\n            add(name, value)'),
 'M2 bare lake env lean (no lakefile flags)':
   ('env lean "${FLAGS[@]}" "${EXTRA[@]}" "$FILE"', 'env lean "${EXTRA[@]}" "$FILE"'),
 'M3 nested tables not flattened':
   ('            flatten(name, value)', '            pass'),
 'M4 clone guard ignored':
   ('python3 -I - "$ROOT" <<\'PY\' || exit 2', 'python3 -I - "$ROOT" <<\'PY\' || true'),
 'M5 lake runs from the caller cwd, not the project root':
   ('cd "$ROOT" || die "cannot enter $ROOT"', ':'),
}
results=[]
try:
    for name,(a,b) in mutants.items():
        assert orig.count(a)==1, name
        open(p,'w').write(orig.replace(a,b))
        r=subprocess.run([sys.executable,'tests/test-lean-check-file.py'],capture_output=True,text=True)
        failed=sorted(set(re.findall(r'^(?:FAIL|ERROR): (\S+)',r.stderr,re.M)))
        results.append({'name':name,'exit':r.returncode,'failed':failed,'tail':r.stderr.strip().splitlines()[-1]})
finally:
    open(p,'w').write(orig)
print(json.dumps(results,indent=1))
