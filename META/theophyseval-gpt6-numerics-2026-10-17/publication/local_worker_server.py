#!/usr/bin/env python3
"""Start or stop only a private fixture's local Wrangler process group."""
import argparse
import json
import os
from pathlib import Path
import signal
import socket
import subprocess
import time
import urllib.request


def port():
    with socket.socket() as sock:
        sock.bind(('127.0.0.1',0));return sock.getsockname()[1]


def identity(pid):
    text=Path(f'/proc/{pid}/stat').read_text();return text[text.rfind(')')+2:].split()[19]


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('action',choices=['start','stop'])
    p.add_argument('--fixture',type=Path,required=True)
    a=p.parse_args();receipt=a.fixture/'private-logs/local-server.json'
    if a.action=='stop':
        data=json.loads(receipt.read_text());pid=data['pid']
        if Path(f'/proc/{pid}').exists():
            assert identity(pid)==data['start_ticks'],'PID reused; refusing signal'
            assert os.getpgid(pid)==pid,'Unexpected process group; refusing signal'
            os.killpg(pid,signal.SIGTERM)
            for _ in range(20):
                if not Path(f'/proc/{pid}').exists():break
                time.sleep(.1)
            # Never signal a reused PID or unrelated group.
            if Path(f'/proc/{pid}').exists() and identity(pid)==data['start_ticks']:
                os.killpg(pid,signal.SIGKILL)
        data['stop_requested']=True;receipt.write_text(json.dumps(data,indent=2)+'\n')
        print(json.dumps({'stopped_own_process_group':pid}));return
    assert not receipt.exists(),'Refusing to start a second server for this fixture'
    http_port=port();inspect_port=port()
    while inspect_port==http_port:inspect_port=port()
    env={k:v for k,v in os.environ.items() if k not in {'CF_API_TOKEN','CF_API_KEY','CLOUDFLARE_API_TOKEN','CLOUDFLARE_API_KEY'}}
    env.update(WRANGLER_SEND_METRICS='false',CI='true',NO_COLOR='1',
        XDG_CONFIG_HOME=str(a.fixture/'private-config'),XDG_CACHE_HOME=str(a.fixture/'private-cache'),
        WRANGLER_LOG_PATH=str(a.fixture/'private-logs/wrangler-internal.log'),TMPDIR=str(a.fixture/'private-tmp'))
    command=[str(a.fixture/'dashboard/node_modules/.bin/wrangler'),'dev','--local','--config','./wrangler.toml',
        '--ip','127.0.0.1','--port',str(http_port),'--inspector-port',str(inspect_port),
        '--persist-to',str(a.fixture/'private-state'),'--show-interactive-dev-session=false','--types=false']
    with (a.fixture/'private-logs/wrangler.log').open('w') as log:
        child=subprocess.Popen(command,cwd=a.fixture/'dashboard',env=env,stdout=log,stderr=subprocess.STDOUT,start_new_session=True)
    data={'pid':child.pid,'start_ticks':identity(child.pid),'command':command,'base_url':f'http://127.0.0.1:{http_port}',
          'mode':'local; remote bindings disabled','private_configuration':True}
    receipt.write_text(json.dumps(data,indent=2)+'\n')
    ready=False
    for _ in range(60):
        if child.poll() is not None:break
        try:
            with urllib.request.urlopen(data['base_url'],timeout=1) as response:
                if response.status==200:ready=True;break
        except Exception:pass
        time.sleep(.5)
    data['ready']=ready;data['startup_exit_code']=child.poll()
    receipt.write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps(data));assert ready,'Private server failed readiness; see retained log'


if __name__=='__main__':main()
