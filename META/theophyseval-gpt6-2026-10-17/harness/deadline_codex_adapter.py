"""Pinned Codex with a conservative task-wide wall deadline, in host state.

Harbor creates one agent per trial and reuses it across its steps. The receipt
also preserves the deadline if an agent object is reconstructed in that trial.
The clock starts at the first solver invocation, includes later verifier/setup
time, and does not start again at a new stage. No task rubric is changed.
"""

import asyncio
import json
import math
import time
from datetime import datetime, timezone
from pathlib import Path

from local_codex_adapter import LocalPinnedCodex
from container_process_guard import ContainerProcessGuardMixin


class TaskWallDeadlineExceeded(RuntimeError):
    """A timeout with a distinct type, avoiding Harbor's per-stage relabeling."""


class TaskWallDeadlineMixin:
    def __init__(self, *args, total_wall_timeout_sec, **kwargs):
        self.total_wall_timeout_sec = float(total_wall_timeout_sec)
        if not math.isfinite(self.total_wall_timeout_sec) or self.total_wall_timeout_sec <= 0:
            raise ValueError("total_wall_timeout_sec must be finite and positive")
        super().__init__(*args, **kwargs)
        # Harbor mounts logs_dir, not its parent trial directory, into the agent.
        self._deadline_path = self.logs_dir.parent / "task-wall-deadline.json"

    def _remaining_task_wall_time(self):
        boot_id = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
        now_mono = time.monotonic()
        now_utc = datetime.now(timezone.utc)
        receipt = {
            "schema_version": 1,
            "total_wall_timeout_sec": self.total_wall_timeout_sec,
            "started_utc": now_utc.isoformat(),
            "started_monotonic": now_mono,
            "deadline_monotonic": now_mono + self.total_wall_timeout_sec,
            "host_boot_id": boot_id,
            "policy": "Wall time from first solver invocation, including subsequent verifier and setup time",
        }
        try:
            # An existing receipt is never replaced; fail closed on inconsistency.
            with self._deadline_path.open("x") as stream:
                json.dump(receipt, stream, indent=2)
                stream.write("\n")
            self._deadline_path.chmod(0o600)
        except FileExistsError:
            receipt = json.loads(self._deadline_path.read_text())
        if receipt["host_boot_id"] != boot_id:
            raise RuntimeError("Task wall deadline cannot be resumed across a host reboot")
        if receipt["total_wall_timeout_sec"] != self.total_wall_timeout_sec:
            raise RuntimeError("Task wall budget changed after the first solver invocation")
        return receipt["deadline_monotonic"] - time.monotonic()

    async def run(self, instruction, environment, context):
        remaining = self._remaining_task_wall_time()
        self.logger.info("Task-wide wall budget: %.6f seconds remaining", remaining)
        if remaining <= 0:
            raise TaskWallDeadlineExceeded("Task-wide wall deadline exhausted before solver stage")
        # Distinguish this deadline from an unrelated TimeoutError raised inside
        # the adapter, e.g. by a network or runtime operation.
        deadline_scope = asyncio.timeout(remaining)
        try:
            async with deadline_scope:
                return await super().run(instruction, environment, context)
        except asyncio.TimeoutError as exc:
            if not deadline_scope.expired():
                raise
            raise TaskWallDeadlineExceeded(
                "Task-wide wall deadline expired during solver stage "
                f"(total budget {self.total_wall_timeout_sec:g} seconds)"
            ) from exc


class DeadlinePinnedCodex(ContainerProcessGuardMixin, TaskWallDeadlineMixin, LocalPinnedCodex):
    """Set kwargs.total_wall_timeout_sec=72000 for the four-stage DFT family."""
