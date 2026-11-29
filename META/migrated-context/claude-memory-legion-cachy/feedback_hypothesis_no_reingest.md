---
name: No re-ingestion of phys-ingested annotations
description: Once a Hypothesis annotation is tagged phys-ingested, never re-add it to a new session briefing
type: feedback
---

Do not re-add Hypothesis annotations tagged `phys-ingested` to new sessions.

**Why:** The `phys-ingested` tag means the annotation has already been processed in a prior session. Re-including it creates noise and duplicate work.

**How to apply:** When `fetch-hypothesis.py` runs during `make session`, only annotations tagged `phys` (not `phys-ingested`) should appear in the session briefing. If you see `phys-ingested` annotations showing up, filter them out or fix the fetch script.
