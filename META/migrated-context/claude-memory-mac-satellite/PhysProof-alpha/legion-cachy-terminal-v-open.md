---
name: legion-cachy-terminal-v-open
description: "OPEN QUESTION: what 'legion-cachy terminal-V' refers to — exhaustive local search found nothing; resolve by probing legion-cachy when online"
metadata: 
  node_type: memory
  type: project
  originSessionId: 63a53cdc-1cfb-4437-9e40-7f619c3f2cc6
---

# "terminal-V" on legion-cachy — unresolved (2026-06-11)

User asked to "ensure compatibility with legion-cachy terminal-V" when setting up the PhysProof Mac clone. Exhaustively searched with zero hits: Claude memory, shell history, the entire PhysProof repo (incl. 1145 JOURNAL files, heartbeats.md, DIRECTIVES.md), Terminal.app/iTerm2/Ghostty profiles, desktop-app configs, OpenClaw nodes config. Not a repo term, not a saved profile.

Best hypotheses: a tmux/terminal session label on legion-cachy itself, or a terminal tab naming scheme in the user's remote-driving setup (desktop app → nanoKVM → legion-cachy, per DIRECTIVES.md s322). legion-cachy was offline (tailnet, last seen ~11:00 2026-06-11; not on local 10.0.0.x LAN) so could not probe.

**To resolve**: when legion-cachy is online (`tailscale status | grep legion-cachy`), SSH in (host alias `legion-cachy`, user mischa) and check `tmux ls`, zellij sessions, window titles, ~/.config terminal configs — or just ask Mischa. Update this file with the answer. See [[physproof-sync-architecture]].

2026-06-11 update: legion probed live — also NOT: tmux/zellij/screen (none installed/running), Konsole profiles (none), Sunshine app names (only Desktop/Low Res Desktop), fish history, VT5 (active VT is 2, tty5 empty). Asked Mischa directly; awaiting answer.
