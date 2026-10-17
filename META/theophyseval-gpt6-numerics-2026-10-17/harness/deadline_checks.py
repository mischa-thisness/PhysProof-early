"""Meaningful local deadline checks, with no inference or credential access."""

import asyncio
import json
import logging
import tempfile
import time
from pathlib import Path

from deadline_codex_adapter import TaskWallDeadlineExceeded, TaskWallDeadlineMixin


class FakeSolver:
    def __init__(self, logs_dir, **kwargs):
        self.logs_dir = logs_dir
        self.logger = logging.getLogger("synthetic-deadline")
        self.calls = 0
        self.cancelled = False

    async def run(self, instruction, environment, context):
        self.calls += 1
        if instruction == "inner-timeout":
            raise asyncio.TimeoutError("synthetic inner runtime timeout")
        try:
            await asyncio.sleep(float(instruction))
        except asyncio.CancelledError:
            self.cancelled = True
            raise


class DeadlineFake(TaskWallDeadlineMixin, FakeSolver):
    pass


async def main():
    outcomes = {}
    with tempfile.TemporaryDirectory(prefix="deadline-unit-") as directory:
        root = Path(directory)
        log = root / "reconstruction" / "agent"
        log.mkdir(parents=True)
        first = DeadlineFake(logs_dir=log, total_wall_timeout_sec=0.20)
        await first.run("0", None, None)
        receipt = (log.parent / "task-wall-deadline.json").read_bytes()
        await asyncio.sleep(0.25)  # Represents inter-stage verifier/setup time.
        second = DeadlineFake(logs_dir=log, total_wall_timeout_sec=0.20)
        try:
            await second.run("0", None, None)
        except TaskWallDeadlineExceeded:
            outcomes["reconstructed_agent_denies_expired_stage"] = second.calls == 0
        outcomes["deadline_receipt_not_reset"] = receipt == (log.parent / "task-wall-deadline.json").read_bytes()
        log2 = root / "active" / "agent"
        log2.mkdir(parents=True)
        active = DeadlineFake(logs_dir=log2, total_wall_timeout_sec=0.05)
        started = time.monotonic()
        try:
            await active.run("10", None, None)
        except TaskWallDeadlineExceeded:
            outcomes["active_stage_cancelled"] = active.cancelled and active.calls == 1
        outcomes["active_stage_elapsed_sec"] = time.monotonic() - started
        changed = DeadlineFake(logs_dir=log, total_wall_timeout_sec=30)
        try:
            await changed.run("0", None, None)
        except RuntimeError:
            outcomes["budget_change_rejected"] = changed.calls == 0
        log3 = root / "inner" / "agent"
        log3.mkdir(parents=True)
        inner = DeadlineFake(logs_dir=log3, total_wall_timeout_sec=10)
        try:
            await inner.run("inner-timeout", None, None)
        except asyncio.TimeoutError as exc:
            outcomes["inner_timeout_preserved"] = (
                type(exc) is asyncio.TimeoutError
                and str(exc) == "synthetic inner runtime timeout"
                and inner.calls == 1
            )
    assert set(outcomes) == {
        "reconstructed_agent_denies_expired_stage",
        "deadline_receipt_not_reset",
        "active_stage_cancelled",
        "active_stage_elapsed_sec",
        "budget_change_rejected",
        "inner_timeout_preserved",
    }
    assert all(value is True for key, value in outcomes.items() if key != "active_stage_elapsed_sec")
    assert outcomes["active_stage_elapsed_sec"] < 1
    print(json.dumps(outcomes, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
