import hashlib,json,os,pathlib,subprocess,sys,time
root=pathlib.Path(__file__).resolve().parents[2]
preview=root/'.lake/quantum-three-preview'
meta=pathlib.Path(__file__).resolve().parent
name=sys.argv[1]
targets=['PhysProof.Physics.Quantum.PageWoottersFiniteWindow','PhysProof.Validation.QuantumInfo.AharonovBohmLocalDetectionBridge','PhysProof.Targets.GridCircuitBoundary']
def inputs():
    files=sorted((preview/'PhysProof').rglob('*.lean'))+[preview/n for n in ['lean-toolchain','lakefile.toml','lake-manifest.json']]
    result={str(p.relative_to(preview)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
    result['wrapper_sha256']=hashlib.sha256((root/'scripts/lake-build.sh').read_bytes()).hexdigest()
    return result
before=inputs();start=time.time();log=meta/(name+'.log')
env=dict(os.environ,LEAN_NUM_THREADS='4',LAKE_NO_EMIT='1',LAKE_QUIET='1',LAKE_BUILD_LOG=str(log),PHYSPROOF_AGENT='Codex quantum three frontier worker',PHYSPROOF_INVESTIGATION_ID='lean436-quantum-three-2026-10-23')
cmd=['bash',str(root/'scripts/lake-build.sh'),*targets]
(meta/(name+'-command.json')).write_text(json.dumps(dict(command=cmd,cwd=str(preview),source_hashes_before=before,started_at=start),indent=2)+'\n')
with open(meta/(name+'-wrapper.log'),'w') as out:
    done=subprocess.run(cmd,cwd=preview,env=env,stdout=out,stderr=subprocess.STDOUT)
after=inputs()
receipt=dict(command=cmd,cwd=str(preview),exit_code=done.returncode,elapsed_seconds=round(time.time()-start,2),source_hashes_before=before,source_hashes_after=after,inputs_unchanged=before==after)
(meta/(name+'-command.json')).write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps({k:v for k,v in receipt.items() if not k.startswith('source_hashes')}))
sys.exit(done.returncode)
