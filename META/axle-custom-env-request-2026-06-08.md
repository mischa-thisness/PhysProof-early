# Track A — AXLE Custom-Environment Request for PhysProof

**Prepared:** 2026-06-08 · **To submit:** `https://forms.gle/CdLKu45tEsRXtFQ29` (the AXLE
capacity / custom-env Google Form) and/or `axle@axiommath.ai`. **Mischa submits** (outward-facing).

**Why a custom env is required.** AXLE's stock environments top out at **lean-4.29.0** and are
**Mathlib-only** (`repo_url/revision/subdir = null`; verified live `GET /v1/environments`,
2026-06-08). PhysProof builds on **`leanprover/lean4:v4.30.0-rc1`** with its own ~266-file library
plus a local path-dep `quantumInfo`. No stock env can elaborate a PhysProof declaration. The
`pnt-4.26.0` environment (Tao's Prime Number Theorem project, baked from a git repo via
`repo_url`+`revision`+`subdir`) is the precedent that proves a custom project library can be baked
into an AXLE environment. We are requesting the same for PhysProof.

---

## Requested environment

| Field | Value |
|---|---|
| `name` | `physproof-4.30` (or your convention) |
| `lean_toolchain` | `leanprover/lean4:v4.30.0-rc1` |
| `repo_url` | *(public mirror — see "Prep on our side" below)* |
| `revision` | *(a pinned commit hash we provide at provisioning; policy TBD — see Q4)* |
| `subdir` | `` (repo root) |
| `imports` | `import PhysProof` (the umbrella module) |
| `description` | PhysProof: physics/computation/information formalized (Yang-Mills scaffolding, AWARENESS, It-from-Bit), Lean 4.30.0-rc1 + Mathlib + in-house QuantumInfo |

---

## The four questions we need answered before this can proceed

These are the load-bearing unknowns; the integration's Track A is gated on them.

1. **rc-toolchain acceptance.** Does the bake pipeline accept a **release-candidate** toolchain
   (`v4.30.0-rc1`), or only released `vX.Y.Z` tags? *(This is the single most important question —
   if rc toolchains are not supported, we need to know the soonest released tag you can target.)*
2. **Provisioning channel.** Does the capacity form provision custom environments, or is direct
   contact / a different process required? What is the typical turnaround?
3. **In-house dependency resolution.** The repo's `quantumInfo` dependency is currently a Lake
   **local path** dep. We will convert it to a git-resolvable dep (see prep below). Does the bake
   run `lake exe cache get` + a full `lake build`, and are private/secondary git deps supported, or
   must every dependency be vendored into the single `repo_url`?
4. **Revision policy + refresh cadence.** Do you bake one pinned `revision` per request, and how is
   the env **refreshed** when we advance the repo (re-request? a self-serve re-bake? track a
   branch)? PhysProof commits many times per session.

Secondary (nice-to-have answers): build-time/size limits; whether `GET /v1/environments` surfaces
our private env once provisioned (for an authenticated key); any pricing/quota beyond the documented
20-concurrent (keyed) limit; whether `permitted_sorries` can be keyed by **declaration name** (vs
in-statement placeholder) — this determines whether our permanent-by-design sorry modules can be
`verify_proof`'d at all.

---

## Prep on our side (before/at provisioning)

- [ ] **Public cloneable repo_url.** Confirm the sourcehut mirror (`scripts/sync-sourcehut.sh`) is
      public + complete, or stand up a public GitHub mirror. The project is open-source, so this is
      acceptable; the bake clones the whole repo.
- [ ] **Make `quantumInfo` git-resolvable.** Today `lakefile.toml:20-21` pins
      `path = "../Lean-QuantumInfo"`. Either (a) publish `Lean-QuantumInfo` as its own public git
      repo and switch the dep to a `git`+`rev`, or (b) vendor it into the PhysProof repo for the env
      build. **Decision needed** (this is the one repo change Track A forces).
- [ ] **Pin a clean revision.** Choose the commit to bake (a known-green `lake build` HEAD).
- [ ] **Provision an `AXLE_API_KEY`** (free, `https://axle.axiommath.ai/app/console`) and set it in
      `.env` so `scripts/axle.py` and the MCP server light up.

---

## What lands once the env exists

`scripts/axle.py` already targets a configurable `AXLE_ENV`; set `AXLE_ENV=physproof-4.30` in `.env`
and every wrapper (`check`/`verify_proof`/`extract_decls`/`disprove`) immediately runs against the
**real** library on the matching toolchain — promoting AXLE from "Mathlib-only-leaf checker" (Track B,
today) to a genuine **independent second oracle** of the local build. The local `lake build` +
`assert_pure_kernel` remains authoritative regardless; AXLE agreement raises confidence, AXLE
disagreement is a bug signal (emitted as `calibration`).
