import json,os,pathlib,signal,sys,time
p=pathlib.Path(sys.argv[1]); name=sys.argv[2]; started=time.time()
def emit(kind, **more):
    stat=pathlib.Path('/proc/self/stat').read_text().split(') ',1)[1].split()
    row=dict(kind=kind,name=name,time=time.time(),pid=os.getpid(),ppid=os.getppid(),pgid=os.getpgid(0),sid=os.getsid(0),start_ticks=stat[19],hup_ignored=signal.getsignal(signal.SIGHUP)==signal.SIG_IGN,**more)
    with (p/(name+'.jsonl')).open('a') as f: f.write(json.dumps(row)+'\n')
def ending(sig, frame):
    emit('signal',signal=sig);sys.exit(128+sig)
signal.signal(signal.SIGTERM,ending)
emit('started',cgroup=pathlib.Path('/proc/self/cgroup').read_text())
while time.time()-started<145:
    emit('heartbeat');time.sleep(1)
emit('deadline_exit')
