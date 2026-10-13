#!/usr/bin/env bash
set -eu
probe_root=$1
python3 - "$probe_root" "$$" <<'INNER'
import json,os,pathlib,sys,time
pid=int(sys.argv[2]); root=pathlib.Path(sys.argv[1]); stat=pathlib.Path(f'/proc/{pid}/stat').read_text().split(') ',1)[1].split()
(root/'launcher.json').write_text(json.dumps(dict(time=time.time(),pid=pid,ppid=int(stat[1]),pgid=os.getpgid(pid),sid=os.getsid(pid),start_ticks=stat[19],cgroup=pathlib.Path(f'/proc/{pid}/cgroup').read_text()),indent=2))
INNER
nohup python3 "$probe_root/probe.py" "$probe_root" nohup </dev/null >"$probe_root/nohup.log" 2>&1 9>&- &
nohup setsid python3 "$probe_root/probe.py" "$probe_root" setsid </dev/null >"$probe_root/setsid.log" 2>&1 9>&- &
for probe_try in {1..100}; do
  [[ -s "$probe_root/nohup.jsonl" && -s "$probe_root/setsid.jsonl" ]] && break
  sleep 0.02
done
printf 'probe launched: %s\n' "$probe_root"
