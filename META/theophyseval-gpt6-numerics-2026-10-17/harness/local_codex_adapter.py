"""Local pinned native Codex installer; execution/auth use unmodified Harbor adapter."""
from pathlib import Path
import hashlib
from harbor.agents.installed.codex import Codex

class LocalPinnedCodex(Codex):
    async def install(self, environment):
        if self._version != "0.162.0-alpha.2":
            raise ValueError("This audited installer requires version 0.162.0-alpha.2")
        binaries = {
            "codex": "3b1015a94344ae22f8556b22ab86f22a2d66a436a36f493a1583088e0831efe1",
            "codex-code-mode-host": "382d17755b1a8905b8653fc4fe8754e57819656da0bb49232cc4619f925be0dc",
        }
        for name, expected in binaries.items():
            source = Path("/usr/lib/chatgpt/resources") / name
            if hashlib.sha256(source.read_bytes()).hexdigest() != expected:
                raise RuntimeError("Pinned public executable hash changed: " + name)
            await environment.upload_file(source, "/usr/local/bin/" + name)
        await self.exec_as_root(environment, command="chmod 755 /usr/local/bin/codex /usr/local/bin/codex-code-mode-host")
        result = await environment.exec(command="/usr/local/bin/codex --version")
        if result.return_code != 0 or self.parse_version(result.stdout or "") != self._version:
            raise RuntimeError("Pinned Codex version verification failed")
