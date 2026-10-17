#!/usr/bin/env python3
"""Copy a Git archive and paper inputs to a fresh private validation fixture."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile
import tempfile


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--private-parent',type=Path,required=True)
    p.add_argument('--dependencies',type=Path,required=True)
    p.add_argument('--pointer',type=Path,required=True)
    a=p.parse_args()
    fixture=Path(tempfile.mkdtemp(prefix='publication-full-worker-',dir=a.private_parent))
    head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=a.source,text=True).strip()
    archive=subprocess.Popen(['git','archive',head],cwd=a.source,stdout=subprocess.PIPE)
    skipped=[]
    def safe(member,destination):
        if member.issym() or member.islnk():
            skipped.append({'name':member.name,'target':member.linkname,'reason':'Archive links excluded from private build fixture'})
            return None
        return tarfile.data_filter(member,destination)
    try:
        with tarfile.open(fileobj=archive.stdout,mode='r|') as stream:
            stream.extractall(fixture,filter=safe)
    finally:
        archive.stdout.close()
    assert archive.wait()==0
    # The fixture lives under the shared gitdir. Give Git-based build metadata
    # its own index/HEAD instead of allowing discovery of the ancestor repo.
    # Existing object bytes are read through an alternate; refs/index/config
    # writes remain entirely inside this newly created fixture.
    common=Path(subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=a.source,text=True).strip())
    subprocess.run(['git','init','-q',str(fixture)],check=True)
    alternate=fixture/'.git/objects/info/alternates'
    alternate.parent.mkdir(parents=True,exist_ok=True)
    alternate.write_text(str(common/'objects')+'\n')
    subprocess.run(['git','symbolic-ref','HEAD','refs/heads/fixture'],cwd=fixture,check=True)
    subprocess.run(['git','update-ref','refs/heads/fixture',head],cwd=fixture,check=True)
    subprocess.run(['git','read-tree',head],cwd=fixture,check=True)
    paper=a.source/'Papers/theophyseval-gpt6'
    inputs={}
    for src in sorted(paper.rglob('*')):
        if not src.is_file() or '__pycache__' in src.parts:continue
        rel=src.relative_to(paper);data=src.read_bytes()
        dst=fixture/'Papers/theophyseval-gpt6'/rel
        dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(data)
        digest=hashlib.sha256(data).hexdigest()
        assert hashlib.sha256(src.read_bytes()).hexdigest()==digest,f'Concurrent change: {rel}'
        inputs[str(rel)]={'sha256':digest,'bytes':len(data)}
    dependencies={}
    for area in ['dashboard','tests']:
        target=a.dependencies/area/'node_modules'
        (fixture/area/'node_modules').symlink_to(target,target_is_directory=True)
        dependencies[area]=str(target)
    (fixture/'private-logs').mkdir();(fixture/'private-tmp').mkdir()
    record={'schema_version':1,'source_checkout':str(a.source),'source_head':head,
        'fixture':str(fixture),'paper_inputs':inputs,'archive_links_omitted':skipped,
        'private_git_index_and_head':True,'read_only_object_alternate':str(common/'objects'),
        'dependency_symlinks_read_only_use':dependencies,'source_audit_available':(paper/'source-audit.json').is_file()}
    for target in [fixture/'fixture-receipt.json',a.pointer]:target.write_text(json.dumps(record,indent=2)+'\n')
    print(json.dumps({'fixture':str(fixture),'source_head':head,'paper_files':len(inputs),'archive_links_omitted':len(skipped),'source_audit_available':record['source_audit_available']}))


if __name__=='__main__':main()
