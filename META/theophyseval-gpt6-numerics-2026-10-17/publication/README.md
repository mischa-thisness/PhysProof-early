# TheoPhysEval GPT-6-Astra publication handoff

This packet prepares a reviewable patch; it does **not** apply it, reserve the
integrator role, merge branches, build the full Worker, or publish anything.
The authoring model is GPT-6-Astra through Codex. No official benchmark jobs,
grader contents, reference solutions, or feedback were read for this work.

The parent supplies the source-bound reading edition in
`Papers/theophyseval-gpt6/`: `main.tex`, `index.html`, `build_web.py`,
`web-receipt.json`, `publication-audit.json`, and `source-audit.json`, together
with its local CSS/template inputs. The parent reports Pandoc 3.9 with native
MathML and inline assets. This packet does not independently validate that
conversion. No PDF import, download route, or PDF compiler is added.

## Changes prepared

`integration.patch` was generated against the parent's checkout. Its seven
input hashes are in `patch-receipt-web-receipt.json`; those files matched canonical main
`ce1efb6933d2651007709c1c940730cbaee7a796` at inspection.

1. `dashboard/src/index.js`: import the HTML, TeX and three public JSON files;
   serve `/theophyseval-gpt6` and its trailing-slash form; serve attachment
   downloads at `/theophyseval-gpt6/main.tex`, `/publication-audit.json`, and
   `/source-audit.json` and `/web-receipt.json` under that same prefix, using the existing security
   headers. TeX is returned as text; JSON is deterministically reserialized,
   so its payload, rather than source whitespace, is the download contract.
2. `dashboard/src/html/papers.js`: add an idempotent, uniquely named helper
   which appends one browser `PP_PAPERS` entry. The browser list is a separate
   literal, not generated from `SITE_PAGES`. Both a deferred initial call and
   the gallery-render call are required to match the current implementation.
   Existing entries and the submitted Gemini helper are preserved.
3. `dashboard/src/lib/site-registry.js`: append the paper metadata, with
   `ownPaperStyle: true` and `fixedTheme: 'light'`, before the pillar section.
4. `dashboard/src/lib/reading-guide.js`: add topics, contribution, and limits.
   No official score or comparative ranking is advertised.
5. `dashboard/esbuild.config.mjs`: add a `.tex` text loader and run
   `build_web.py --check` before bundling. The standard build remains minified.
6. `dashboard/src/data/glossary-coverage.json`: add only a minimum concept map
   using six existing glossary IDs. The existing inventory, dates and other
   concept mappings are untouched. This is terminology coverage, not a new
   scientific review or a claim of complete glossary coverage.
7. `Papers/README.md`: add a standalone entry and ledger row explicitly marked
   prepared, pending a publication receipt. There is no `Papers/index.html` in
   the inspected checkout. The dashboard `/papers` gallery is separate from
   the per-module generator `scripts/papers-index.py`.

No extra generated dashboard asset or `scripts/bundle-*.js` is needed because
the Worker imports the canonical reading HTML directly. The transitive
`/paper-manifests` catalogue is independent of serving and listing the paper;
its anchor entry may be added by the integrator after the formal module is
landed and the dependency stores are regenerated. This patch does not claim
that a speculative manifest was computed or add a formal module inventory
entry without the integrator's landing check.

## Ownership at inspection

The following registry claims still block unilateral edits even though their
leases are stale. The named integrator must resolve them or obtain an explicit
owner handoff before applying the patch:

- `theophyseval-gemini-4-argon-routes-2026-10-17`, submitted at
  `ed47ffd08add8e6815a91f16cc71a461511b3e49`, owns `index.js`, `html/papers.js`,
  `site-registry.js`, `reading-guide.js`, and the separate manifest files.
- `gemini-wilson-records-and-stores-2026-10-17`, active, owns
  `dashboard/src/data/glossary-coverage.json` among its stores.
- `dashboard-reader-freshness-2026-10-17`, submitted at
  `8e758b2b4d8165b660fa43e76c933c90bdf45e6e`, owns `client-app.js`; this patch
  avoids that file and preserves its separate changes.

The canonical checkout had unrelated generated-store and journal changes.
None was reset or staged. No new conflicting claim on the build config or
`Papers/README.md` appeared in the filtered registry, but ownership must be
checked again at application time.

Only Gemini's four routing-interface changes were used for the compatibility
fixture. Their card/guide metadata incidentally displays the other model's
advertised score. That claim was not investigated, copied into this paper,
or used as evidence. No Gemini manuscript, solution, calculation, or grader
was read. The fixture retains the other route as opaque existing content.

## Generate and review

Use absolute paths for a caller's current checkout and output files. For
example, run from the fixed worker commit that contains this packet:

```sh
python3 META/theophyseval-gpt6-numerics-2026-10-17/publication/prepare_patch.py \
  --checkout /ABS/INTEGRATOR_CHECKOUT \
  --output /ABS/PRIVATE/theophyseval-publication.patch \
  --receipt /ABS/PRIVATE/theophyseval-publication-receipt.json
```

The generator only reads its seven source files and the glossary ID catalogue;
its only writes are the explicitly requested output and receipt. It refuses
missing or duplicated insertion anchors, unknown glossary IDs, and any
pre-existing GPT-6 paper registration instead of guessing a reconciliation.
Regenerate against the actual integration checkout after landing the reviewed
Gemini routing dependency: do not apply an old patch with forced offsets.

Then the **named integrator**, after resolving the recorded ownership holds,
reviews `git diff` and uses `git apply --check` before applying the patch.
This packet deliberately does not run that operation on a real checkout.

## Validation performed

`validation.json` retains the initial passing fixture run before the requested
source-audit download was added. `validation-with-source-audit.json` retains
the first passing extended run. `validation-final.json` binds the first frozen
scripts by SHA-256. The subsequent `validation-normalized.json` is the final
receipt after patch-context whitespace normalization described below. The
subsequent `validation-web-receipt.json` binds the final web-receipt-download
follow-up. It also explicitly asserts GPT-6-Astra in the card and registry
labels; `gpt6` in paths and JavaScript identifiers is a stable route/code slug,
not a different model attribution.

The initial commit `24bee3b4d` retained a passing applicable patch, but
`git diff --cached --check` reported nine lone-space context lines inside that
patch artifact. The shell command sequence continued into a normal signed
commit instead of stopping at that diagnostic. No target source had trailing
whitespace. The generator now emits Git-accepted empty context lines; all
three application/behavior fixtures were rerun and a fresh diff check was
required before the follow-up commit. The original patch hash and receipts
remain recorded in `patch-receipt.json` and the initial commit. This is a
patch-storage correction, with unchanged intended target-file hashes.

Three private fixtures were populated solely with these allowed source files:
the current parent checkout, canonical main `ce1efb693...`, and that main with
the four interface changes from Gemini routing commit `ed47ffd08...`. Every
prepared patch passed `git apply --check`, applied only inside its fixture,
and matched all expected output hashes. Existing lines survived in order;
the sole modified original line is the addition of `.tex` to the loader map.

Node syntax checks passed for all changed JavaScript and for the emitted
gallery script. Executing the gallery helper twice leaves exactly one GPT-6-Astra
card; the existing sentinel and Gemini helper/card remain intact. Extracted
route branches, with synthetic HTML/TeX/audit objects and stubbed chrome/link
transforms, passed HTML and trailing-slash responses, exact TeX text,
attachment/security headers, all three JSON payloads, and absent PDF routes.
Across three fixtures, nine negative controls rejected a missing route
anchor, missing `lean4` glossary concept, and partial existing registration.
Repeat generation after application was also rejected in each fixture.

All caller source hashes remained unchanged during the test. These checks
are source/interface checks, **not** a full Worker integration or browser test.

## Integrator validation and publication

After landing the fixed proof/evidence dependencies and applying the reviewed
patch, run the paper check, normal build, JavaScript gate, reader contract and
dashboard smoke. Run the full Lean build via the project wrapper before
canonical integration; retain its separate receipt.

```sh
python3 Papers/theophyseval-gpt6/build_web.py --check
npm --prefix dashboard run build
node scripts/validate-dashboard-js.js dashboard/dist/index.js
node tests/papers-reading-contract.mjs
python3 scripts/check-glossary-coverage.py --gate
bash scripts/lake-build.sh
```

The normal dashboard build regenerates several shared stores and other paper
assets; it belongs in the prepared integrator checkout, not a worker's
unclaimed checkout. The full glossary gate may report unrelated pending
module/domain inventories; report them and resolve ownership instead of
weakening or bypassing the gate.

For the browser check, explicitly start Wrangler with
`--config dashboard/wrangler.toml` (from the repository root) or
`--config ./wrangler.toml` (from `dashboard/`). The unqualified smoke runner
may otherwise discover the separate ancestor Papers Pages configuration.
Run `node tests/dashboard-smoke.js --url http://127.0.0.1:PORT` against that
dedicated server, then stop only the server that was started for this check.

Add a focused browser/Worker contract patterned after
`tests/stoke-paper-routes.mjs`, checking the actual built page at 1440, 768 and
360 pixels: complete manuscript and MathML, no page errors or horizontal
overflow, working anchors, return/related-reading links, one searchable
`data-paper="/theophyseval-gpt6"` card, matching TeX SHA-256, semantic equality
for all three JSON downloads, and 404 for `/paper.pdf` and `/main.pdf` under the
paper route. Do not infer this from the synthetic route tests.

Publication then uses the existing integrator-owned `make deploy` path, which
runs bundlers, build, JavaScript and startup checks, upload, production smoke
and freshness checks. Do not use the raw Wrangler deploy script as a shortcut.
Finally repeat the focused page/download checks against the live URL and
record the exact landed source revision and returned artifact hashes.
Submission, canonical integration, deployment and public readback remain four
separate outcomes.

## Full local Worker validation

`full-worker-final/receipt.json` records a fresh private fixture based on root
worker HEAD `66a212223a6b6508b4dd546c71ab94a65cd4e87a`, the proposed integration
patch, and the complete current paper directory. The tested manuscript hash is
`172c1f67df0884dad802ab8649575cbe337b54096429bfe3d1e93854765bf6fa`;
the tested HTML hash is
`e67453fe49abaf97deb93370058583cdcb9ba1b0a5255003babd00c33fc4db98`.
The fixture has its own Git HEAD/index and reads source objects and installed
Node dependencies without modifying them. Two historical archive symlinks
were omitted safely. All generated stores and bundle writes stayed private.

The normal dashboard build, JavaScript gate, 26-route/130-script reader
contract, and full standard dashboard smoke all pass. The standard smoke
retains one D3 fallback soft warning with external dependencies blocked.
The focused real-Worker browser contract passes at 1440, 768 and 360 pixels:
165 MathML nodes, eight local-result rows and two raw-track-result rows,
working anchors, no browser errors, one correctly labeled searchable card,
all four downloads, and no PDF route. TeX bytes match exactly; the three
JSON downloads match semantically. The web receipt binds the canonical HTML.
Native MathML also renders with JavaScript disabled. Mobile screenshots were
visually inspected. The private server was stopped by its recorded PID/start
identity and process group.

The earlier 360-pixel overflow failure remains unchanged in
`full-worker-preliminary/`. The paper owner's inline-MathML scrolling fix
resolves it in this final candidate without changing shared chrome. An initial
final-candidate copy was refreshed after a typesetting-only prose correction;
both input manifests and both build logs are retained. These checks do not
claim full Lean replay, deployment, public readback, or valid isolated benchmark
conditions. The build correctly reports that its whole-repository Lean surface
receipt is unavailable. The evidence supports the local publication integration
and leaves the named integrator's final gates intact.
