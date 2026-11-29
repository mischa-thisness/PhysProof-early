---
name: feedback_volunteer_the_delta_across_seats
description: "s851b — in a shared tree, an 'unexplained' instrument reading in one seat is usually the OTHER seat's change; volunteer your measured delta (method + numbers + widths) instead of waiting to be asked"
metadata:
  type: feedback
---

**s851b (2026-08-18, two seats on one working tree).** I added the Atlas chip to
the header nav and measured its cost with a controlled A/B: render the page,
measure `#header` height, remove the anchor from the live DOM, re-measure,
re-insert — everything else (including the peer's uncommitted CSS) held fixed.
Result: 0px at 1440/1280/1024/960/800/768/600/390, but **+48px between ~810–920px**
(131 → 179), a band containing 834.

The peer was at that moment treating a production reading of 255px at 844×390
against a 207px baseline as an unexplained regression **in their own CSS**.
255 − 207 = 48. Two independent methods, agreeing to the pixel, and the anomaly
was never theirs.

**Why:** in a shared tree the instrument cannot distinguish whose change moved
the number. The seat that made the change is the only one who can cheaply
isolate it — and the other seat will otherwise spend real time bisecting their
own work looking for something that was never there.

**How to apply:** when you touch a surface another seat measures, run the
isolation yourself (remove-and-remeasure in the live DOM beats rebuilding two
arms), and send it unprompted with the method, the numbers, and the widths —
including the widths THEY audit, named as theirs. Say plainly which of their
open anomalies your change does and does not explain ("your 1440 reading is not
this; if 834 comes back +48, that one is mine"). Put the trade-off in the commit
message too, so it outlives the chat. Related: [[project_parallel_scaling]],
[[feedback_sendmessage_forks_running_subagent]].
