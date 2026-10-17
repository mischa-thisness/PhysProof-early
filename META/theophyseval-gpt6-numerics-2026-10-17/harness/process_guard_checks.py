"""Synthetic Docker lifecycle regression; no model, credentials, or official task.

Uses Harbor's unmodified streamed/buffered Docker output collectors with real
docker exec processes. It is not a complete Harbor trial or benchmark score.
Run: python process_guard_checks.py --output /absolute/private/new-directory
"""

import argparse
import asyncio
import json
import logging
import shlex
import uuid
from pathlib import Path

from harbor.environments.docker.docker import DockerEnvironment
from container_process_guard import ContainerProcessGuardMixin
from deadline_codex_adapter import TaskWallDeadlineExceeded, TaskWallDeadlineMixin


async def docker(*args):
    process = await asyncio.create_subprocess_exec(
        "docker", *args, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE
    )
    stdout, stderr = await process.communicate()
    if process.returncode:
        raise RuntimeError("Synthetic docker command failed: " + stderr.decode())
    return stdout.decode().strip()


class SyntheticEnvironment:
    def __init__(self, name):
        self.name = name

    async def exec(self, *, command, user="root", timeout_sec=None, on_output=None):
        process = await asyncio.create_subprocess_exec(
            "docker", "exec", "--user", user, self.name, "bash", "-c", command,
            stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.STDOUT,
        )
        collector = (DockerEnvironment._collect_streamed_output if on_output
                     else DockerEnvironment._collect_buffered_output)
        kwargs = {"timeout_sec": timeout_sec}
        if on_output:
            kwargs["on_output"] = on_output
        return await collector(process, **kwargs)

    async def stop(self, *, delete=False):
        await docker("stop", self.name)


async def discard(line, stream):
    pass


class LongSyntheticSolver:
    def __init__(self, logs_dir, **kwargs):
        self.logs_dir = logs_dir
        self.logger = logging.getLogger("synthetic-process-guard")
        self.calls = 0

    async def run(self, instruction, environment, context):
        self.calls += 1
        if instruction == "inner-timeout":
            raise asyncio.TimeoutError("synthetic inner runtime timeout")
        mode = instruction
        child = (
            "import os,signal,time; from pathlib import Path; "
            "signal.signal(signal.SIGTERM,signal.SIG_IGN); "
            "Path('/tmp/child-pid').write_text(str(os.getpid())); "
            "time.sleep(1.5); Path('/tmp/late-child-marker').write_text('CONTINUED'); "
            "time.sleep(30)"
        )
        code = (
            "import subprocess,time; from pathlib import Path; "
            "p=subprocess.Popen(['python3','-c'," + repr(child) + "], "
            "start_new_session=True,stdin=subprocess.DEVNULL,"
            "stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL); "
            "Path('/tmp/solver-started').write_text('yes'); "
            + ("time.sleep(30)" if mode == "long" else "time.sleep(0.1)")
        )
        return await environment.exec(
            command="python3 -c " + shlex.quote(code), on_output=discard
        )


class Unguarded(TaskWallDeadlineMixin, LongSyntheticSolver):
    pass


class Guarded(ContainerProcessGuardMixin, TaskWallDeadlineMixin, LongSyntheticSolver):
    pass


async def inspect(environment):
    code = (
        "import json,os; from pathlib import Path; "
        "p=Path('/tmp/baseline-pid'); pid=int(p.read_text()); "
        "print(json.dumps({'baseline_alive':Path('/proc/'+str(pid)).exists(),"
        "'late_marker':Path('/tmp/late-child-marker').exists(),"
        "'child_started':Path('/tmp/child-pid').exists()}))"
    )
    result = await environment.exec(command="python3 -c " + shlex.quote(code))
    assert result.return_code == 0
    return json.loads(result.stdout)


async def run_case(root, image, mode):
    name = "physproof-synthetic-deadline-" + mode + "-" + uuid.uuid4().hex[:8]
    await docker("run", "-d", "--name", name, "--network", "none", "--cpus", "0.25",
                 "--memory", "256m", image, "python3", "-c", "import time; time.sleep(120)")
    env = SyntheticEnvironment(name)
    logs = root / mode / "agent"
    logs.mkdir(parents=True)
    try:
        # A pre-existing unrelated baseline process must survive deadline cleanup.
        baseline_code = (
            "import os,time; from pathlib import Path; "
            "Path('/tmp/baseline-pid').write_text(str(os.getpid())); time.sleep(90)"
        )
        await docker("exec", "-d", name, "python3", "-c", baseline_code)
        for unused in range(40):
            ready = await env.exec(command="test -f /tmp/baseline-pid")
            if ready.return_code == 0:
                break
            await asyncio.sleep(0.05)
        cls = Unguarded if mode == "unguarded" else Guarded
        budget = 0.8 if mode == "later" else (5 if mode == "inner" else 0.5)
        solver = cls(logs_dir=logs, total_wall_timeout_sec=budget)
        caught = None
        if mode == "later":
            await solver.run("return", env, None)
            # Inject a synthetic residual child after the prior normal cleanup
            # to test the later-stage rejection's independent cleanup path.
            residual = LongSyntheticSolver(logs_dir=logs)
            await residual.run("return", env, None)
            await asyncio.sleep(0.9)
            # Reconstruct to test the immutable host baseline and deadline too.
            solver = cls(logs_dir=logs, total_wall_timeout_sec=budget)
        try:
            await solver.run("inner-timeout" if mode == "inner" else "long", env, None)
        except (TaskWallDeadlineExceeded, asyncio.TimeoutError) as exc:
            caught = {"type": type(exc).__name__, "message": str(exc)}
        await asyncio.sleep(1.7)
        state = await inspect(env)
        termination = logs.parent / "task-process-termination.jsonl"
        receipt = [json.loads(line) for line in termination.read_text().splitlines()] if termination.exists() else []
        result = {"exception": caught, "solver_calls": solver.calls, "state": state,
                  "termination_receipts": receipt}
        if mode == "inner":
            assert caught["type"] == "TimeoutError" and solver.calls == 1
            assert receipt[-1]["solver_phase_outcome"] == "TimeoutError"
            assert not receipt[-1]["signaled"]
        else:
            assert caught["type"] == "TaskWallDeadlineExceeded"
            assert state["child_started"] and state["baseline_alive"]
            assert state["late_marker"] == (mode == "unguarded")
            if mode != "unguarded":
                assert receipt and not receipt[-1]["remaining_live_post_baseline"]
                assert receipt[-1]["container_pid1_preserved"]
            if mode == "later":
                assert solver.calls == 0
                assert receipt[-1]["signaled"]
                # A further rejected stage must retain its timeout classification,
                # append cleanup evidence, and never invoke a solver.
                try:
                    await solver.run("long", env, None)
                except TaskWallDeadlineExceeded:
                    result["repeated_expired_stage_preserves_classification"] = solver.calls == 0
                assert result["repeated_expired_stage_preserves_classification"]
        (logs.parent / "result.json").write_text(json.dumps(result, indent=2) + "\n")
        return result
    finally:
        await docker("rm", "-f", name)


async def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--image", default="python:3.13-slim")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=False)
    digest = await docker("image", "inspect", args.image, "--format", "{{json .RepoDigests}}")
    results = {"kind": "synthetic infrastructure regression, not official evaluation",
               "image": args.image, "image_repo_digests": json.loads(digest), "cases": {}}
    for mode in ("unguarded", "active", "later", "inner"):
        results["cases"][mode] = await run_case(args.output, args.image, mode)
    (args.output / "results.json").write_text(json.dumps(results, indent=2) + "\n")
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
