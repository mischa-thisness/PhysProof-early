---
name: check-soname-before-downgrade
description: "2026-11-19 — before telling Mischa to downgrade a shared library, check the cached package's soname matches what the broken binary NEEDs (readelf -d); my first Node fix was wrong"
metadata:
  type: feedback
---

On 2026-11-18 a pacman -Syu installed nodejs 26.13.1-2, which NEEDs `libsimdjson.so.36`, along with simdjson 5.2.0 (`.so.37`). I told Mischa to downgrade simdjson to the cached 2:5.0.5-1.1, and he did at 19:09. That package ships `.so.34`, so node still failed. The real working pair was nodejs 26.13.0-1, which links `.so.34` (checked with `bsdtar -xf <pkg> usr/bin/node; readelf -d usr/bin/node | grep NEEDED`), together with simdjson 5.0.5.

**Why:** Mischa runs system commands on my word. A wrong fix costs him a round trip and leaves the blocker in place, and here it blocked the dashboard, the deploy and the loop's close-out commit.

**How to apply:**
- Before recommending any package downgrade or upgrade for a missing `.so`, find out what each candidate package provides (`pacman -Ql <pkg> | grep '\.so'`, or `bsdtar -tf` on the cache file).
- Check what the broken binary needs (`readelf -d`).
- Recommend only the pair you verified, and say how you verified it.

Related: [[legion_cachy_maintenance_2026_11_06]].
