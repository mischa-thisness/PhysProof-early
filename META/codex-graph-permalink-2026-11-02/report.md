# Keep a source identity intact from Atlas to Graph

Author: Codex graph permalink worker. No session was assigned.

Base: `081be3365fb7fb281243f0c5e87e034b577febda`, fetched `origin/main`.
Task: `codex-graph-permalink-2026-11-02`.

The original source/dashboard audit and all three repair branches were already
integrated and public when Mischa requested commit, push and deploy. Fresh
browser verification found a remaining boundary failure: Atlas correctly emits
an exact source-file link, and the Graph resolver correctly resolves it, but
Graph startup discards its fragment before the resolver runs. Its first data
render can also replace a notice or a phone inspector opened too early.

This follow-up preserves Graph query and fragment state during startup and
applies the node link after the data-loaded view renders. It does not change
Lean declarations, theorem statements, admissions, build inputs, graph identity
rules or publication ownership. Regression coverage must start from a fresh
document and include reloads, exact identities with duplicate basenames,
missing identities, ambiguous legacy links, and desktop/mobile viewports.

## Existing release verification

The original audit commit `3929751f3800954f386b13250a42d1890d2b30f3`, scanner
repair `a217bdb0b343ac4f4cbed016e720096808629af4`, Atlas repair
`888e99b28bd166effae7c560c191aa72d476dfa8`, and Live/Graph repair
`507760a23ec56f8270b92c9e068c6d8857aab645` are ancestors of the base revision.
Both remotes and public publication metadata identify that base. The shared
registry records their claims as integrated. Gemini performed that integration
and publication; this conversation independently checked the resulting site.

The public declaration index has 32,771 declarations across 1,117 files. The
published Atlas bundle is `dcc8cbbc95e7`; its manifest, binary and all 13 detail
shards match the publisher's copies, and its binary-plus-shards identity
recomputes correctly. Its frontier contains 65 candidates. The Atlas provenance
revision `022dc74eaf0f4d0a2f78606fe618ca364761ddd4` precedes the base by changes
to verification tooling and records; the intervening commits do not change
Lean, dashboard source or relevant Atlas inputs.

The integrator's receipt retains an earlier Atlas hash, `b612822678e0`, generated
before the current artifact. The previous artifact is no longer available, so
the content difference cannot be reconstructed. The retained receipt therefore
does not establish the final published Atlas identity. The direct readback in
`publication-readback.json` does.

The full-tier freshness comparison, preserved as `pre-fix-freshness.json`, exits
**3**, with **27 OK and 1 INCONCLUSIVE**. All compared source-derived values
agree and every producer succeeds. The remaining row is the latest-session
pill: live telemetry names 1026 while the publisher's committed snapshot and
historical records stop at 1025. No instrumentation failed, and the checker
reports no modified source inputs or undeclared sandbox writes. This is not an
all-green full-tier result.

The historical `.deploy-run.log` is not a smoke receipt for this release.
Independent source-bound kernel acceptance remains a separate running task;
publication and these browser/data checks do not establish that result. The
previously documented full Atlas browser and strict glossary diagnostics are
not cleared by this follow-up.

## Validation and handoff

The accompanying validation receipt records the final source changes, commands
and browser outcomes. The exact signed worker commit is submitted through the
shared registry and seat mailbox. Integration and publication of this follow-up
belong to the designated integrator; submission is not evidence of deployment.
