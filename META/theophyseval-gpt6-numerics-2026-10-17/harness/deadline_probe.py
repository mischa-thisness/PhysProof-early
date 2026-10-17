"""Synthetic agent used to exercise the deadline through Harbor's real stages."""

from deadline_codex_adapter import TaskWallDeadlineMixin
from synthetic_probe import IsolationProbe


class DeadlineProbe(TaskWallDeadlineMixin, IsolationProbe):
    pass
