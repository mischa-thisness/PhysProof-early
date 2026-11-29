---
name: video-ingestion-recipe
description: How to ingest a YouTube talk (transcript + slides) for a PhysProof "X, Compiled" paper without the browser player
metadata:
  type: reference
---

Recipe that worked on 2026-09-03 for the Tegmark IPAM talk (nRrt7AczYV4):

- **Transcript**: `yt-dlp --skip-download --dump-json <url>` → take `automatic_captions['en-orig'|'en']` json3 URL → fetch with `curl -s -A Mozilla/5.0` (urllib timed out) → merge `events[].segs[].utf8` into 30-second timestamped paragraphs. ~45 k chars for a 52-min talk; print in two halves to stay under tool-output caps.
- **Slides**: the embedded YouTube player in the Claude-in-Chrome tab never started (state -1) from the player API *or* from a synthetic click, and per-frame `ffmpeg -ss <t> -i <googlevideo url>` seeks time out. What works: `yt-dlp -f 135` (854×480 mp4 dash video-only, ~144 MB; no progressive 360p format exists) then local `ffmpeg -loglevel error -ss <t> -i file.mp4 -frames:v 1 -q:v 3 frames/f_<t>.jpg` for each timestamp — 34 frames in seconds. Read them with the Read tool.
- **Where**: scratchpad only (`/private/tmp/claude-501/.../scratchpad/{frames,probes}`), never the repo.
- **Research fan-out that worked**: 3 Explore agents (paper idiom · in-house math · session mechanics) + 2 web agents (papers behind the talk · the verification half) + 1 Mathlib API agent + 1 `lake env lean` probe agent that type-checks every candidate theorem in scratch before any repo edit. Agent dispatch is gated on the 40-doc reading contract (`scripts/verify-docs-read.py`) — read all mandated docs first.

Related: [[physproof-sync-architecture]].
