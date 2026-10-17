"""Stop post-baseline processes only in one dedicated Linux agent container.

Baseline and receipts live in the host trial directory, never in the solver's
mounted log directory. This requires a separate verifier environment: a grader
must never share the container whose post-baseline processes are solver-owned.
The helper reads process identity metadata only, never command lines or environs.
"""

import base64
import json
import shlex
from pathlib import Path


# Executed by python3 *inside* the dedicated agent container, not on the host.
PROCESS_HELPER = r'''
import base64, json, os, signal, sys, time
from pathlib import Path

def processes():
    out = {}
    for p in Path('/proc').iterdir():
        if not p.name.isdigit():
            continue
        try:
            raw = (p / 'stat').read_text()
            fields = raw[raw.rfind(')') + 2:].split()
            out[int(p.name)] = {'start': fields[19], 'ppid': int(fields[1]), 'state': fields[0]}
        except (FileNotFoundError, ProcessLookupError):
            pass
    return out

def identity(pid, p):
    return [pid, p['start']]

mode = sys.argv[1]
initial = processes()
if mode == 'snapshot':
    print(json.dumps({'schema_version': 1, 'pid1': identity(1, initial[1]),
                      'baseline': [identity(pid, p) for pid, p in initial.items()]}))
    raise SystemExit(0)
if mode != 'terminate':
    raise RuntimeError('Unknown process helper mode')
baseline = json.loads(base64.b64decode(sys.argv[2]))
if baseline['pid1'] != identity(1, initial[1]):
    raise RuntimeError('Container identity changed; refusing process termination')
protected = {tuple(p) for p in baseline['baseline']}
pid = os.getpid()
while pid in initial:
    protected.add(tuple(identity(pid, initial[pid])))
    pid = initial[pid]['ppid']

def targets():
    return {pid: p for pid, p in processes().items()
            if pid != 1 and p['state'] != 'Z'
            and tuple(identity(pid, p)) not in protected}

signaled = set()
def send(pid, p, sig):
    # Bind the signal to one process, then recheck its start ticks. PID reuse
    # after the check cannot redirect a pidfd signal to a different process.
    fd = None
    try:
        fd = os.pidfd_open(pid)
        now = processes().get(pid)
        if now is None or now['start'] != p['start'] or now['state'] == 'Z':
            return
        signal.pidfd_send_signal(fd, sig)
        signaled.add(tuple(identity(pid, p)))
    except ProcessLookupError:
        pass
    finally:
        if fd is not None:
            os.close(fd)

# Freeze first so a detached or reparented descendant cannot keep forking while
# siblings are terminated. Preserve the helper's complete ancestor chain.
for unused in range(3):
    for pid, p in targets().items():
        send(pid, p, signal.SIGSTOP)
    time.sleep(0.02)
for pid, p in targets().items():
    send(pid, p, signal.SIGTERM)
    send(pid, p, signal.SIGCONT)
time.sleep(0.2)
for unused in range(3):
    for pid, p in targets().items():
        send(pid, p, signal.SIGKILL)
    time.sleep(0.05)
remaining = [identity(pid, p) for pid, p in targets().items()]
print(json.dumps({'schema_version': 1, 'signaled': sorted(signaled),
                  'remaining_live_post_baseline': remaining,
                  'container_pid1_preserved': identity(1, processes()[1]) == baseline['pid1']}))
if remaining:
    raise SystemExit(2)
'''


async def process_helper(environment, mode, baseline=None):
    command = "python3 -c " + shlex.quote(PROCESS_HELPER) + " " + shlex.quote(mode)
    if baseline is not None:
        encoded = base64.b64encode(json.dumps(baseline).encode()).decode()
        command += " " + shlex.quote(encoded)
    result = await environment.exec(command=command, user="root", timeout_sec=10)
    if result.return_code != 0:
        # Helper output is metadata only; do not include arbitrary environment
        # stderr in a new report, particularly if a runtime has been modified.
        raise RuntimeError("Container process helper failed: " + mode)
    return json.loads(result.stdout)


class ContainerProcessGuardMixin:
    async def _ensure_process_baseline(self, environment):
        path = self.logs_dir.parent / "task-process-baseline.json"
        if path.exists():
            return json.loads(path.read_text())
        baseline = await process_helper(environment, "snapshot")
        try:
            with path.open("x") as stream:
                json.dump(baseline, stream, indent=2)
                stream.write("\n")
            path.chmod(0o600)
        except FileExistsError:
            baseline = json.loads(path.read_text())
        return baseline

    async def run(self, instruction, environment, context):
        baseline = await self._ensure_process_baseline(environment)
        outcome = "completed"
        try:
            return await super().run(instruction, environment, context)
        except BaseException as exc:
            outcome = type(exc).__name__
            raise
        finally:
            # Harbor's separate grader still shares a verifier-log bind mount
            # with the agent. Quiesce even after success, before grading starts,
            # so detached children cannot watch logs or mutate frozen outputs.
            try:
                receipt = await process_helper(environment, "terminate", baseline)
            except BaseException:
                # Fail closed inside this task-owned environment only. A failed
                # cleanup is an infrastructure failure, never a benchmark pass.
                await environment.stop(delete=False)
                raise RuntimeError("Process cleanup failed; dedicated agent environment stopped")
            receipt["solver_phase_outcome"] = outcome
            path = self.logs_dir.parent / "task-process-termination.jsonl"
            with path.open("a") as stream:
                json.dump(receipt, stream)
                stream.write("\n")
            path.chmod(0o600)
