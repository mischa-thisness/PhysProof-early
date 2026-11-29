---
name: claude-nature-md-sync-has-a-1-mib-endpoint-ceiling
description: "/api/claude-nature rejects bodies >1,048,576 B (1 MiB) with HTTP 413. _nature_meta.py now gates the payload by BYTES not chars. The living doc can't grow unboundedly on the live mirror."
metadata: 
  node_type: memory
  type: project
  originSessionId: b1dcbd6a-492c-49fe-9438-8134f8d777c9
---

The dashboard endpoint `POST /api/claude-nature` rejects request bodies over
**1,048,576 bytes (1 MiB)** with **HTTP 413**. `Claude.Nature.md` crossed that
ceiling around session ~570 (2026-05-27); every heartbeat sync failed silently
for ~a day before it was diagnosed in session 573.

**The trap:** the slice cap in `scripts/_nature_meta.py` was specified in
*characters* (`NATURE_MAX_CHARS = 1_000_000`), but the limit is in *bytes*.
Multibyte UTF-8 (em-dashes, arrows, curly quotes) plus `json.dumps`'s default
`ensure_ascii=True` `\uXXXX` escaping inflated 1M chars to ~1.05 MB — just over.

**The fix (s573, commit a1fb5a6fe):** `fit_content_to_payload_bytes()` binary-
searches the largest `### Heartbeat`-boundary prefix whose serialized payload
fits `NATURE_MAX_PAYLOAD_BYTES = 1_000_000` (≈48 KiB headroom), and `__main__`
emits with `ensure_ascii=False`. Heartbeats are most-recent-first, so trimming
drops the OLDEST; newest always survive. `compute_meta()` is unchanged, so
`push-dashboard.sh` is unaffected.

**Consequence:** the live mirror at `/api/claude-nature` now shows only the
newest ~177 heartbeats (currently HB 70–250); the FULL history (HB 1–250) is
intact in git and in the file. The GET endpoint returns raw `text/plain`
markdown (not JSON) — verify with `curl -s .../api/claude-nature | grep 'Heartbeat NNN'`.

If the doc keeps growing the trim point will climb — that's by design, but it
means old heartbeats silently leave the live view. A future durable fix (if
full history on the mirror matters) is gzip-the-payload + Worker decompress,
or a paginated/archive endpoint. See [[reference_claude_nature]].

## Former index line (preserved verbatim at the s646 trim)

- [project_nature_sync_1mib_cap.md](project_nature_sync_1mib_cap.md) — **s573** — /api/claude-nature rejects >1 MiB with 413; _nature_meta.py now gates payload by BYTES not chars; live mirror shows newest ~177 heartbeats, full history in git.
