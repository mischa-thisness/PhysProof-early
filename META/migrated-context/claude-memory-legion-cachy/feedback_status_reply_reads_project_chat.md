---
name: status-reply-reads-project-chat
description: 2026-11-12 — before answering "Updates?" in a thread, read the project chat for rulings newer than the last receipt on main; a receipt's hold list goes stale the moment Mischa approves
metadata:
  type: feedback
---

On 2026-11-12 Mischa asked "Updates?" in my thread at 06:10Z. I checked `origin/main`, the registry and the integrator's receipt, and reported the count correction as "still held". It was not: Mischa had approved all six Gemini branches in the project chat at 05:51Z, after that receipt was written, and the integrator was already building the merge. The coordinator had to send a correction.

**Why:** a receipt on main records the holds as of its commit. Approvals arrive in the project chat (or another thread), not in the repo, so repo state alone lags the decision.

**How to apply:** for any status question, call `read_project_chat` (a short page) before replying, and date every "held" or "waiting on" claim with the receipt it comes from. Related: [[a_proposal_is_a_dated_question]], [[verify_off_the_pointed_path]].
