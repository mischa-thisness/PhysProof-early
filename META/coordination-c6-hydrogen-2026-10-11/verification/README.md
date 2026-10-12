# C6 verification evidence

Start with `index.json`. This bundle separates the full baseline test matrix at
`1fff5cb456f9deceb70bc915f54ddb87990d99eb` from focused final verification at
`3c55ba59cd598247ebc228f3dccf6393bbb28b0e`.

Baseline: all 56 umbrella entries were exercised individually after `make test`
stopped. Initially 53 passed and 3 failed. Running the real heartbeat producer in
the disposable clone resolved its ignored-file prerequisite; the repeated
umbrella still exited 2 at the missing `.emit-stats-done` gate. The separate
header-stats C3 failure remains. No false flag was created and neither inherited
failure was repaired here. The baseline additional 23 + 10 tests, build and local
smoke passed with copied local dependencies, including Wrangler 4.85.0.

Final: 30 receipt tests, 10 unified-validation tests, the pinned dashboard build,
and browser smoke passed. Smoke recorded 16 passing assertions and 1 soft D3
fallback warning. Final dependencies: esbuild 0.25.12, Wrangler 4.94.0 and
Puppeteer 23.11.1. `npm ci` used the supplied locks, an isolated cache and explicit
empty user/global npm configurations; no lockfile changed. The final smoke
record includes a vacant-port check and child process ancestry from the exact
final checkout. APIs/CDN are intercepted, so this is not publication evidence.

Every run retains command argv/cwd, UTC times, exit code and stdout/stderr hashes.
Source manifests identify tracked bytes with SHA256 and Git blob IDs. The final
original checkout and disposable clone both retained their tracked bytes; no
tracked artifact was regenerated differently. Two original-source changes
during the baseline window belong to the coordinator's C6 repair and are named
in the baseline report. No verifier writes occurred in the original checkout.

`manifest.json` hashes every other bundled file. Relative artifact names resolve
beside their referring JSON. Absolute cwd/argv paths document where commands ran.
Clones, dependencies, caches and private configuration are excluded. The initial
invalid sandbox attempt is disclosed in `invalid-attempt.json` and excluded from
valid results. All original logs remain outside Git at the recorded location.
