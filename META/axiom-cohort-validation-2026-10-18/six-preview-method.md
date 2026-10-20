# Six-retirement snapshot lineage and preview method

The proof source is pinned to `ab20d1b3198a6dbb76f1c0d5b0f078787e1acd21`.
A separate disposable snapshot was copied with `cp -a --reflink=auto` from the
completed, strictly verified five-retirement snapshot at
`6494125080b1363ca415ee6c3520a56b473b3825`. Separate private Git metadata and
index bind the new snapshot; the canonical checkout was not edited.

The six snapshot restores only differing tracked bytes to the pinned candidate.
All 859 unchanged Lean/configuration inputs retain the actual five-build
metadata. The nine changed/new Lean paths are the SOConnectivity assembly,
six new SpecialOrthogonal support modules, and two catalogue comment updates.
There are 868 total inputs. No timestamp normalization or artifact freshness
bypass was used.

The full wrapper ran once with artifact restoration disabled
(`LAKE_ARTIFACT_CACHE=false`, `LAKE_NO_CACHE=true`), `LEAN_NUM_THREADS=4`, CPU
0-7 affinity and nice10. Worker identity was explicit, session unset and
`LAKE_NO_EMIT=1`. It passed9182 jobs, genuinely compiling70 changed project
modules. Root lint reported zero errors in25238 declarations plus24285 generated
ones with six linters. All868 source/config hashes and mtimes stayed fixed,
there are no stale/missing ileans, and the expensive structural-scan trace
retains its five-build key. Dependencies were reused; this is not independent
clean kernel replay.

The unused `PHYSPROOF_BUILD_LOG` environment variable supplied at launch did
not override the wrapper's documented `LAKE_BUILD_LOG`. The wrapper correctly
used `.last-build-output`; after completion that exact raw log and sidecars
were copied to owned META as `six-full-build01.log*`. The separate console log
and source-bound receipt preserve this transparently.

After the proof build, the exact reviewed receipt-selector script from commit
`6278aa73a8b84e6e5c12eaca789de5affea14530` was applied as a tooling overlay.
It changes no Lean/configuration input. The strict selector validates the
actual full-build receipt and log under their identical repository-relative
META paths. `PHYSPROOF_SURFACE_RECEIPT` selects that receipt for the normal
npm bundle; historical receipts remain immutable.

The normal payload producer runs with `DASHBOARD_PAYLOAD_OUT`, no session or
sync credentials. Strict Atlas export uses no stale bypass. The generated
125-axiom payload, Atlas binary/detail files and exact source files are loaded
into a private local Miniflare KV store. Real-data browser checks use no API
interception and verify all six former axioms as theorems, exact source bytes,
current visible count, the selected build receipt, and each Atlas/source-viewer
entry. Ordinary fixture smoke is reported separately. Logs, hashes, screenshots
and structured readback determine the final report; preparation alone is not
claimed as a successful browser check.

The local preview is not a main integration or public deployment. Its selected
receipt link points to the repository path intended for eventual publication;
the browser check does not assert that the worker evidence is already present
on public main.
