Moving a summary into a narrower row exposed a small assumption in the old
layout: even the word “Progress” could shrink and split. The value was correct,
but its label became harder to read. The fix preserves the label and lets the
session description wrap. Checking real session titles caught what a short
fixture did not make obvious.

Progress and Roadmap now belong beside Live's machine readings, and the journal
header has its space back after removing account usage gauges. The existing
refresh path still supplies the summary. Local browser and smoke checks pass;
the public result still needs the coordinated publication check.

In plain language: a sign can say the right thing and still be hard to read
when it is squeezed into a new spot. Keeping the heading whole makes its
description easier to follow. This describes presentation, not proof strength.
<!-- plg: conf=95 -->
