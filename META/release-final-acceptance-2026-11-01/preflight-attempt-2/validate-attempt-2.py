#!/usr/bin/env python3
"""Offline parser/AST/receipt controls; never start a clone, guard or producer."""
import argparse
import ast
import contextlib
import copy
import datetime as dt
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import sys
from types import SimpleNamespace
from unittest.mock import patch

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
SCRIPT=HERE/'prepare-public-attempt.py'
PRIOR=HERE.parent/'preflight/prepare-public-attempt.py'
PRIOR_SHA='18ffc3baf753856c93b90b093563333678724fbc0929a29d70a6c1a8841a35a1'

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def write(path,payload):
    with path.open('x') as f:f.write(payload)

def main():
    rows=[];commands=[]
    def check(name,okay,**detail):
        rows.append({'name':name,'passed':bool(okay),**detail})
        assert okay,name
    check('attempt1-original-immutable',sha(PRIOR)==PRIOR_SHA==sha(HERE/'prepare-public-attempt.attempt-1.py'))
    spec=importlib.util.spec_from_file_location('attempt2',SCRIPT)
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
    old=ast.parse(PRIOR.read_text());new=ast.parse(SCRIPT.read_text())
    for p in HERE.glob('*.py'):
        ast.parse(p.read_text(),filename=str(p))
        check('syntax-whitespace-'+p.name,all(x==x.rstrip() for x in p.read_text().splitlines()))
    funcs=lambda t:{n.name:ast.dump(n) for n in t.body if isinstance(n,ast.FunctionDef) and n.name!='main'}
    old_f=funcs(old);new_f=funcs(new)
    check('all-existing-helper-asts-unchanged',all(new_f[k]==v for k,v in old_f.items()))
    main_new=next(n for n in new.body if isinstance(n,ast.FunctionDef) and n.name=='main')
    main_old=next(n for n in old.body if isinstance(n,ast.FunctionDef) and n.name=='main')
    assignment=lambda t,name:next(n.value for n in ast.walk(t) if isinstance(n,ast.Assign) and any(isinstance(v,ast.Name) and v.id==name for v in n.targets))
    for name in ('eligible','env'):
        check(name+'-ast-unchanged',ast.dump(assignment(main_old,name))==ast.dump(assignment(main_new,name)))
    # Compile precisely the actual parser prefix, ending at parse_args. No filesystem
    # validation, subprocess, clone or scheduler is reachable from this function.
    prefix=[]
    for node in main_new.body:
        prefix.append(copy.deepcopy(node))
        if isinstance(node,ast.Assign) and any(isinstance(x,ast.Name) and x.id=='a' for x in node.targets):break
    prefix.append(ast.Return(ast.Name(id='a',ctx=ast.Load())))
    parse=ast.FunctionDef(name='parse_only',args=copy.deepcopy(main_new.args),body=prefix,decorator_list=[])
    code=ast.fix_missing_locations(ast.Module(body=[parse],type_ignores=[]))
    ns={'argparse':argparse,'Path':Path,'positive_finite_seconds':module.positive_finite_seconds,'__doc__':module.__doc__}
    exec(compile(code,str(SCRIPT),'exec'),ns)
    required=['--commit','a'*40,'--branch','main','--attempt-root','/synthetic/new-attempt',
              '--toolchain-root','/synthetic/toolchain','--heavy-lock-dir','/synthetic/lock','--task','synthetic-attempt2']
    def parsed(extra):
        with patch.object(sys,'argv',[str(SCRIPT),*required,*extra]),contextlib.redirect_stderr(io.StringIO()):
            return ns['parse_only']()
    defaults=parsed([])
    check('default-budgets-independent',(defaults.kernel_timeout,defaults.total_timeout,defaults.queue_timeout,defaults.envcheck_timeout)==(21600,28800,1800,7200))
    for option in ['--kernel-timeout','--total-timeout','--queue-timeout','--envcheck-timeout']:
        for value in ['0','-1','nan','inf','-inf','1.5','1e9','9'*400]:
            try:parsed([option+'='+value])
            except SystemExit as error:check(option+'-reject-'+value[:18],error.code==2)
            else:raise AssertionError((option,value))
        for value in ['1','21600','43200']:
            args=parsed([option,value])
            check(option+'-accept-'+value,getattr(args,option[2:].replace('-','_'))==int(value))
    args=parsed(['--kernel-timeout','21601','--total-timeout','43200'])
    bundle=Path('/synthetic/new-attempt/bundle');attempt=bundle.parent;checkout=attempt/'checkout'
    producer=eval(compile(ast.Expression(assignment(main_new,'producer_command')),str(SCRIPT),'eval'),{}, {'a':args,'bundle':bundle})
    expected=['python3','-B','scripts/verify-checkout.py','--output',str(bundle),
              '--kernel-manifest','verification/selected-theorems.json','--kernel-timeout','21601','--proof-evidence']
    check('actual-producer-command-exact-custom-budget',producer==expected)
    guard=eval(compile(ast.Expression(assignment(main_new,'command')),str(SCRIPT),'eval'),{}, {'a':args,'attempt':attempt,'producer_command':producer})
    check('actual-guard-total-separate',guard[guard.index('--timeout')+1]=='43200' and guard[guard.index('--')+1:]==producer)
    scheduler_call=next(n for n in ast.walk(main_new) if isinstance(n,ast.Call) and isinstance(n.func,ast.Name) and n.func.id=='read_scheduler_receipt')
    expected_receipt=eval(compile(ast.Expression(scheduler_call.args[1]),str(SCRIPT),'eval'),{}, {'a':args,'checkout':checkout,'producer_command':producer,'env':{'PHYSPROOF_AGENT':'Codex final acceptance worker'}})
    fixture={**expected_receipt,'schema_version':1,'status':'failed','exit_code':3,
             'cleanup_complete':True,'residual_pids':[],'timed_out':False,'signal':None,
             'startup_error':None,'subreaper_enabled':True,'subreaper_error':None,
             'proc_discovery_errors':0,'workers_mode':'configured_advisory','actual_workers':None}
    check('actual-scheduler-command-positive',module.scheduler_problems(fixture,expected_receipt)==[])
    for label,altered in [('missing',producer[:7]+producer[9:]),('wrong',[('21602' if x=='21601' else x) for x in producer]),('duplicate',producer+['--kernel-timeout','21601'])]:
        check('scheduler-command-refuses-'+label,bool(module.scheduler_problems({**fixture,'command':altered},expected_receipt)))
    record_expr=assignment(main_new,'record')
    budget_expr=next(v for k,v in zip(record_expr.keys,record_expr.values) if isinstance(k,ast.Constant) and k.value=='timeout_budgets_seconds')
    budgets=eval(compile(ast.Expression(budget_expr),str(SCRIPT),'eval'),{}, {'a':args})
    check('capture-records-four-actual-budgets',budgets=={'kernel':21601,'total':43200,'queue':1800,'envcheck':7200})
    # Real CLI subprocesses are limited to --help and deliberately invalid parse.
    # The existing scheduler suite calls predicates only, never starts a guard.
    for label,argv,wanted in [
        ('help',['python3','-B',str(SCRIPT.relative_to(ROOT)),'--help'],0),
        ('scheduler-gate-controls',['python3','-B',str((HERE/'test-scheduler-gate.py').relative_to(ROOT))],0),
        ('oversized-kernel-cli',['python3','-B',str(SCRIPT.relative_to(ROOT)),*required,'--kernel-timeout','9'*400],2),
    ]:
        start=dt.datetime.now(dt.timezone.utc).isoformat()
        result=subprocess.run(argv,cwd=ROOT,capture_output=True,timeout=30)
        out=HERE/(label+'.stdout.txt');err=HERE/(label+'.stderr.txt')
        write(out,result.stdout.decode());write(err,result.stderr.decode())
        commands.append({'argv':argv,'cwd':str(ROOT),'started_at':start,'exit_code':result.returncode,'stdout':out.name,'stdout_sha256':sha(out),'stderr':err.name,'stderr_sha256':sha(err)})
        check(label+'-exit',result.returncode==wanted)
        if label=='scheduler-gate-controls':
            suite=json.loads(result.stdout)
            check('all70-prior-scheduler-controls-pass',suite['all_passed'] is True and suite['control_count']==70)
        elif label=='oversized-kernel-cli':
            check('oversized-parser-rejects-before-path-or-clone','Timeout must be a positive finite integer' in result.stderr.decode() and not result.stdout)
    check('attempt1-still-immutable',sha(PRIOR)==PRIOR_SHA)
    result={'schema_version':1,'kind':'attempt2-wrapper-offline-validation','passed':all(x['passed'] for x in rows),'control_count':len(rows),'inherited_scheduler_control_count':70,'controls':rows,'commands':commands,'source_sha256':sha(SCRIPT),'attempt1_wrapper_sha256':sha(PRIOR),'target_commit':None,'target_branch':None,'actual_attempt_launched':False,'actual_release_admitted':False,'boundaries':['Actual commit and branch remain CLI inputs; no future SHA is asserted.','Whole-second positive finite kernel budget is stricter than the producer positive-finite-float interface.','Guard total budget is independent; planned total 43200 must be supplied explicitly.','32/48 GiB external host resource envelope is parent-owned and not installed by this wrapper.','Only offline parser/AST/predicate/fixture controls and help ran; no clone, guard, producer, build or replay.']}
    write(HERE/'validation-receipt.json',json.dumps(result,indent=2)+'\n')
    print(json.dumps({'passed':result['passed'],'control_count':len(rows),'prior_scheduler_controls':70,'wrapper_sha256':sha(SCRIPT),'receipt_sha256':sha(HERE/'validation-receipt.json')}))

if __name__=='__main__':main()
