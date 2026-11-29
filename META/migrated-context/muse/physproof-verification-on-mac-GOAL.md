# PhysProof verification on Mac

Goal ID: goal_910007e6f661
Goal slug: physproof-verification-on-mac

## Description
Mischa moved the PhysProof axiom verification from the RAM-limited VM to his Mac, where a self-contained script in ~/physproof-mac/ builds and runs both #print axioms checks. The script was corrected to use his local checkout at /Users/m/projects/PhysProof-alpha in place, without cloning over it or switching commits, so results will describe local HEAD rather than the audited pin.
