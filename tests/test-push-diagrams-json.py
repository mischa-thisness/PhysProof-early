#!/usr/bin/env python3
"""push-diagrams.sh builds its upload JSON safely (SEC-19, audit 2026-11).

The script used to paste the SVG path into `python3 -c` source and the file
name into a hand-built JSON string, so a file name with a quote broke out of
both. It now passes them as argv and builds each entry with json.dumps. This
runs the real script in a scratch project with a stub curl that records the
request body, and checks the body is valid JSON carrying the names verbatim.

Offline: stub curl only; never reads a real .env.
Run: python3 tests/test-push-diagrams-json.py
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash") or "/bin/bash"


class PushDiagramsJson(unittest.TestCase):
    def test_crafted_names_stay_data(self):
        names = ['plain', 'quo"te', "apos'trophe", 'brace},{"name":"x']
        if os.name == "nt":
            # '"' is not a legal Windows file name, and Git for Windows does not
            # translate an argv path that holds a "'" for the native Python.
            names = [n for n in names if '"' not in n and "'" not in n]
        with tempfile.TemporaryDirectory() as tmp:
            project = Path(tmp, "project")
            (project / "scripts").mkdir(parents=True)
            (project / "docs/diagrams").mkdir(parents=True)
            for script in ("push-diagrams.sh", "_dotenv.sh"):
                shutil.copy(ROOT / "scripts" / script, project / "scripts" / script)
            for name in names:
                (project / "docs/diagrams" / (name + ".svg")).write_text("<svg>%s</svg>" % name)
            bin_dir = Path(tmp, "bin")
            bin_dir.mkdir()
            (bin_dir / "curl").write_text(
                '#!/bin/bash\ncat >/dev/null\n'
                'while [ $# -gt 0 ]; do\n'
                '  if [ "$1" = "--data-raw" ]; then printf "%s\\n" "$2" >> "$BODIES"; shift; fi\n'
                '  shift\ndone\nprintf 200\n')
            (bin_dir / "python3").write_text('#!/bin/bash\nexec "%s" "$@"\n' % Path(sys.executable).as_posix())
            for stub in ("curl", "python3"):
                (bin_dir / stub).chmod(0o755)
            bodies = Path(tmp, "bodies")
            env = {k: v for k, v in os.environ.items() if not k.startswith("PHYSPROOF_")}
            env.update(PATH=str(bin_dir) + os.pathsep + os.environ["PATH"], BODIES=bodies.as_posix(),
                       PHYSPROOF_SYNC_KEY="placeholder-sync-key", PHYSPROOF_DASH_URL="https://dash.example",
                       PHYSPROOF_CRED_FILE=str(Path(tmp, "none")))
            result = subprocess.run([BASH, str(project / "scripts/push-diagrams.sh")], cwd=project,
                                    env=env, capture_output=True, text=True, timeout=60)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            sent = []
            for line in bodies.read_text().splitlines():
                sent.extend(json.loads(line)["diagrams"])
            self.assertEqual(sorted(d["name"] for d in sent), sorted(names))
            for d in sent:
                self.assertEqual(d["content"], "<svg>%s</svg>" % d["name"])


if __name__ == "__main__":
    unittest.main(verbosity=1)
