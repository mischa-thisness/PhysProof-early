#!/usr/bin/env python3
"""Pinned TheoPhysEval intake; keeps official reference data outside the repo.

This utility never prints task answers or grader contents. Its access check and
download do not constitute a benchmark run. It uses an existing authorized HF
login and never accepts account agreements or creates credentials.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tomllib
import urllib.error
import urllib.request

DATASET = 'RameshChandra1/TheoPhysEval'
REVISION = '6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d'
URL = 'https://huggingface.co/datasets/' + DATASET


def private_directory():
    return Path(subprocess.check_output(['git','rev-parse','--absolute-git-dir'],text=True).strip()) / 'theophyseval-official'


def token():
    # Standard, task-specific credential locations only. Never log values.
    for name in ('HF_TOKEN','HUGGING_FACE_HUB_TOKEN'):
        if os.environ.get(name):
            return os.environ[name]
    path = Path(os.environ.get('HF_TOKEN_PATH',Path(os.environ.get('HF_HOME',Path.home()/'.cache/huggingface'))/'token'))
    return path.read_text().strip() if path.is_file() else None


def access():
    req=urllib.request.Request(URL+'/resolve/'+REVISION+'/tasks/axion-dielectric-conversion/task.toml')
    credential=token()
    if credential:
        req.add_header('Authorization','Bearer '+credential)
    try:
        with urllib.request.urlopen(req,timeout=30) as response:
            body=response.read()
            return {'status':'accessible','http_status':response.status,'sha256':hashlib.sha256(body).hexdigest(),
                    'credential_available':bool(credential),'official_score':None}
    except urllib.error.HTTPError as exc:
        return {'status':'access_blocked','http_status':exc.code,'credential_available':bool(credential),
                'official_score':None,'action':'Authorize dataset access and authenticate hf locally; never paste a token into a report.'}
    except (urllib.error.URLError,TimeoutError) as exc:
        return {'status':'network_unavailable','error_type':type(exc).__name__,'official_score':None}


def download():
    from huggingface_hub import snapshot_download
    check=access()
    if check['status']!='accessible':
        return check
    directory=private_directory()
    directory.mkdir(parents=True,exist_ok=True,mode=0o700)
    snapshot_download(repo_id=DATASET,repo_type='dataset',revision=REVISION,local_dir=directory,token=token())
    manifest=[]
    for p in sorted(directory.rglob('*')):
        if p.is_file() and '.cache' not in p.parts:
            manifest.append({'path':p.relative_to(directory).as_posix(),'bytes':p.stat().st_size,
                             'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
    return {'status':'downloaded','directory':str(directory),'revision':REVISION,
            'files':manifest,'reference_policy':'Solvers receive task instruction/environment only; tests and solutions stay evaluator-side.',
            'official_score':None}


def verify():
    """Compare opaque payload bytes with authenticated, pinned Hub metadata."""
    from huggingface_hub import HfApi
    directory=private_directory()
    rows=[]
    for entry in HfApi(token=token()).list_repo_tree(
        DATASET,repo_type='dataset',revision=REVISION,recursive=True
    ):
        if not hasattr(entry,'blob_id'):
            continue
        path=directory/entry.path
        if not path.is_file():
            rows.append({'path':entry.path,'verified':False,'reason':'missing'})
            continue
        body=path.read_bytes()
        expected=entry.lfs.sha256 if entry.lfs else entry.blob_id
        actual=(hashlib.sha256(body).hexdigest() if entry.lfs else
                hashlib.sha1(b'blob '+str(len(body)).encode()+b'\0'+body).hexdigest())
        rows.append({'path':entry.path,'bytes':len(body),
                     'expected_algorithm':'sha256' if entry.lfs else 'git-blob-sha1',
                     'expected_digest':expected,'actual_digest':actual,
                     'verified':len(body)==entry.size and actual==expected})
    ok=bool(rows) and all(row['verified'] for row in rows)
    return {'status':'verified' if ok else 'verification_failed',
            'files_verified':len(rows),'all_hashes_match':ok,
            'total_bytes':sum(row.get('bytes',0) for row in rows),'files':rows,
            'note':'Authenticated metadata is required: anonymous gated-repository metadata may redact LFS hashes.',
            'official_score':None}


def prepare_multistep():
    """Copy both DFT tasks privately and change only verifier isolation metadata."""
    source=private_directory()
    destination=source.parent/'theophyseval-adapted'
    if destination.exists():
        raise SystemExit('Adapted directory already exists; preserve it and use its receipt.')
    destination.mkdir(mode=0o700)
    changes=[]
    for relative in ('tasks/all-electron-to-crystal',
                     'tasks-isolated/all-electron-to-crystal-isolated'):
        original=source/relative
        copied=destination/relative
        shutil.copytree(original,copied)
        config=copied/'task.toml'
        before=config.read_text()
        parsed=tomllib.loads(before)
        if 'environment_mode' in parsed['verifier']:
            raise RuntimeError('Release isolation metadata changed; re-audit required.')
        after=before.replace('[verifier]\n','[verifier]\nenvironment_mode = "separate"\n',1)
        expected=tomllib.loads(before)
        expected['verifier']['environment_mode']='separate'
        if tomllib.loads(after)!=expected:
            raise RuntimeError('Isolation adaptation changed unexpected metadata.')
        config.write_text(after)
        count=0
        for path in sorted(original.rglob('*')):
            if not path.is_file():
                continue
            name=path.relative_to(original)
            copy=copied/name
            if name.as_posix()!='task.toml' and path.read_bytes()!=copy.read_bytes():
                raise RuntimeError('Adaptation changed task payload: '+str(name))
            count+=1
        changes.append({'task':relative,'files_checked':count,
                        'changed_file':'task.toml','changed_field':'verifier.environment_mode',
                        'old_effective_value':'shared','new_value':'separate',
                        'before_sha256':hashlib.sha256(before.encode()).hexdigest(),
                        'after_sha256':hashlib.sha256(after.encode()).hexdigest(),
                        'all_other_payload_bytes_unchanged':True})
    return {'status':'adapted_private_copy','directory':str(destination),
            'changes':changes,'official_score':None,
            'scope':'Disclosed isolation correction; no instructions, scientific environments, rubrics, tests or solutions altered.'}


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('action',choices=['access','download','verify','prepare-multistep','run-command'])
    p.add_argument('--receipt',type=Path)
    args=p.parse_args()
    if args.action=='run-command':
        harness=Path(__file__).resolve().parents[1]/'META/theophyseval-gpt6-2026-10-17/harness'
        result={'status':'configuration_available',
                'argv_by_track':{track:['harbor','run','--config',str(harness/('job-'+track+'-single.json'))]
                                 for track in ('realistic','isolated')},
                'pythonpath':str(harness),
                'requirements':['Authenticated dataset access','Agent inference authentication configured without revealing credentials',
                'Review task environment and ensure verifier files are absent until after agent execution',
                'Freeze all answers before inspecting verifier feedback','Record full per-problem outcomes, including failures'],
                'warning':'Recorded configs contain machine-specific paths. Read the run protocol before reproducing. Four-stage tasks require separate verification and a total deadline, and are excluded here. Never overwrite an existing job or treat a rerun as the original attempt.',
                'official_score':None}
    else:
        result={'access':access,'download':download,'verify':verify,
                'prepare-multistep':prepare_multistep}[args.action]()
    result.update(dataset=DATASET,revision=REVISION)
    rendered=json.dumps(result,indent=2)+'\n'
    if args.receipt:
        args.receipt.write_text(rendered)
    print(rendered,end='')
    if result['status'] in ('access_blocked','network_unavailable','verification_failed'):
        raise SystemExit(2)


if __name__=='__main__':
    main()
