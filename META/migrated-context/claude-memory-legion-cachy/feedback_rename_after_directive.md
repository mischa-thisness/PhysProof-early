---
name: Rename conversation after first directive
description: After user's first distinct directive prompt, output /rename command on its own line so they can one-click copy
type: feedback
originSessionId: 84dec1a5-8888-4ea5-aefa-7057b524cfa9
---
After the user gives their first distinct directive prompt in a session, output a `/rename` command on its own line with a short descriptive name. Don't ask, don't hedge — just output it.

**Why:** Mischa wants every session auto-named based on the work directive. /rename is a built-in CLI command that can't be invoked programmatically, so output it as a copyable line.

**How to apply:** After processing the user's first substantive request, include on its own line:

`/rename short-descriptive-name`

Keep it 2-4 words, kebab-case, based on the core task. Do this once per session, early. Don't prefix with "Suggested rename:" — just the raw command.
