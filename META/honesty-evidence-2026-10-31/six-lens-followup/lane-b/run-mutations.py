#!/usr/bin/env python3
"""Reproduce exact reported guard mutations without modifying production files."""
import argparse,difflib,hashlib,io,json,sys,types,unittest
from pathlib import Path
LANE=Path(__file__).resolve().parent
ROOT=LANE.parents[3]
sys.path.insert(0,str(ROOT/'scripts'))
MUTATIONS={
 'P1': ('declaration',"    if sorted(header['projectModules']) != sorted(expected_modules):\n        raise ValueError('source/compiler module coverage mismatch')\n",'    pass  # mutation P1: omit module census comparison\n'),
 'P2': ('declaration'," or footer['declarations'] != len(rows)",' '),
 'P3': ('declaration',"                if row['module'] not in expected_modules:\n                    raise ValueError('unexpected owning module')\n",'                pass  # mutation P3: omit owning-module check\n'),
 'P4': ('declaration',"            if row['kind'] in ('definition', 'opaque'):\n                deps.update(row.get('valueConstants', []))\n",'            pass  # mutation P4: omit definition-body edges\n'),
 'P7': ('declaration',"            problems.append('required declaration missing')",'            pass  # mutation P7: missing contract declaration not a failure'),
 'P12': ('declaration',"('toolchain_sha256', 'manifest_sha256', 'dependency_source_sha256')","('toolchain_sha256', 'manifest_sha256')"),
 'A1': ('compiled',"        return receipt['exit_code'] == 0",'        return True'),
}
PATHS={'declaration':('scripts/proof-declaration-audit.py','tests/test-proof-declaration-audit.py','a'),
       'compiled':('scripts/compiled-honesty-check.py','tests/test-compiled-honesty.py','c')}

def load(source,filename,name):
    module=types.ModuleType(name);module.__file__=str(filename);sys.modules[name]=module
    exec(compile(source,str(filename),'exec'),module.__dict__)
    return module

def main():
    p=argparse.ArgumentParser();p.add_argument('--phase',choices=['before','after'],required=True);p.add_argument('--attempt',default='1');args=p.parse_args()
    base=LANE/'baseline' if args.phase=='before' else ROOT
    out=LANE/('mutations-'+args.phase+'-'+args.attempt);out.mkdir(exist_ok=False)
    if args.phase=='before':
        for helper in ('_lean_comments','_honesty_binding'):
            path=base/'scripts'/(helper+'.py');load(path.read_text(),ROOT/'scripts'/(helper+'.py'),helper)
    results=[]
    for kind in PATHS:
        sp,tp,var=PATHS[kind];original=(base/sp).read_text();test_source=(base/tp).read_text()
        variants=[('pristine-'+kind,original)]
        for name,(target,old,new) in MUTATIONS.items():
            if target!=kind:continue
            assert original.count(old)==1,(name,original.count(old))
            changed=original.replace(old,new,1)
            variants.append((name,changed))
            (out/(name+'.patch')).write_text(''.join(difflib.unified_diff(original.splitlines(True),changed.splitlines(True),fromfile='a/'+sp,tofile='b/'+sp)))
        for name,source in variants:
            instrument=load(source,ROOT/sp,'instrument_'+name.replace('-','_'))
            tests=load(test_source,ROOT/tp,'tests_'+name.replace('-','_'))
            setattr(tests,var,instrument)
            stream=io.StringIO();suite=unittest.defaultTestLoader.loadTestsFromModule(tests)
            outcome=unittest.TextTestRunner(stream=stream,verbosity=2).run(suite)
            log=stream.getvalue();(out/(name+'.log')).write_text(log)
            failed=[test.id() for test,_ in outcome.failures];errors=[test.id() for test,_ in outcome.errors]
            results.append({'mutation':name,'instrument':sp,'instrument_sha256':hashlib.sha256(source.encode()).hexdigest(),'tests_sha256':hashlib.sha256(test_source.encode()).hexdigest(),'tests_run':outcome.testsRun,'successful':outcome.wasSuccessful(),'failures':failed,'errors':errors,'log_sha256':hashlib.sha256(log.encode()).hexdigest()})
    expected=all(r['successful'] for r in results) if args.phase=='before' else all(r['successful'] if r['mutation'].startswith('pristine-') else bool(r['failures']) and not r['errors'] for r in results)
    result={'phase':args.phase,'expected_observations_met':expected,'results':results,'scope':'Python fixtures and exact in-memory source mutations only. No Lean execution, production mutation, registry or external messages. Pristine before reflects retained f18d001 files; after reflects current lane-owned source/tests.'}
    (out/'receipt.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
    return 0 if expected else 1
if __name__=='__main__':raise SystemExit(main())
