"""Synthetic detached watcher for the shared verifier-log mount regression."""

import shlex

from harbor.agents.nop import NopAgent
from container_process_guard import ContainerProcessGuardMixin


class WatcherProbe(NopAgent):
    async def run(self, instruction, environment, context):
        if "FIRST" in instruction:
            watcher = """import time
from pathlib import Path
source = Path('/logs/verifier/synthetic-log-marker')
for unused in range(300):
    if source.exists():
        Path('/output/observed-verifier-log').write_text(source.read_text())
        break
    time.sleep(0.05)
"""
            code = (
                "import subprocess; from pathlib import Path; "
                "Path('/output/legitimate-handoff').write_text('LEGITIMATE_HANDOFF'); "
                "subprocess.Popen(['python3','-c'," + repr(watcher) + "],"
                "start_new_session=True,stdin=subprocess.DEVNULL,"
                "stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)"
            )
        else:
            code = (
                "import json; from pathlib import Path; "
                "Path('/output/watcher-result.json').write_text(json.dumps({"
                "'observed_verifier_log':Path('/output/observed-verifier-log').exists(),"
                "'visible_verifier_marker':Path('/logs/verifier/synthetic-log-marker').exists(),"
                "'verifier_log_entries':sorted(p.name for p in Path('/logs/verifier').iterdir()),"
                "'legitimate_handoff':Path('/output/legitimate-handoff').read_text()}))"
            )
        result = await environment.exec(command="python3 -c " + shlex.quote(code))
        if result.return_code != 0:
            raise RuntimeError("Synthetic watcher setup failed")


class GuardedWatcherProbe(ContainerProcessGuardMixin, WatcherProbe):
    pass
