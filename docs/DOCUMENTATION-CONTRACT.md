# Reading instructions by task

Approved in s920, replacing the all-`docs/*.md` startup requirement. The shared
manifest is `scripts/mandatory_docs.py`. Its four core files carry identity,
honesty, authority and continuity. Topic manuals supply specialized procedures.

```sh
# Show core plus the manuals for this task, with missing files visible.
python3 scripts/mandatory_docs.py --topic proof --path PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean
# Persist this scope for startup, briefing composition and dispatch checking.
export PHYSPROOF_DOC_TOPICS=proof,architecture,axioms,lifecycle
python3 scripts/verify-docs-read.py --json
# Full audit inventory, independent of the small reading core.
python3 scripts/mandatory_docs.py --all
```

Choose topics before specialist work; `--path` is a routing aid, not a proof that
it captured every conceptual dependency. Cross-module changes need architecture;
axiom retirement and statement repairs need axioms; session orchestration needs
lifecycle; papers require the papers-index skill. Read further referenced sources
when the task relies on them. Unknown topics fail rather than silently narrowing
the contract. New docs are reference material until explicitly routed.

Briefing composition and transcript verification share `PHYSPROOF_DOC_TOPICS`.
Proof-agent prompts add proof/parallel plus routes from assigned files. For a
standalone agent transcript, pass `--tier agent --path FILE` to verify that same
scope. The dispatch hook verifies the coordinator's selected contract; it does
not claim that an as-yet-unstarted agent has read its manuals.

The verifier currently understands Claude `Read` transcript entries. Full reads
and complete untruncated tiled reads count. An unsupported or absent transcript
is unverified, never self-certified by a flag or a generated fixture. Self-tests
use synthetic transcripts only as fixtures. Topic choice itself is an authored
scope decision and cannot be inferred from a read count.

Format recognition uses structured top-level envelopes. Claude assistant/user
messages identify the supported format; surrounding metadata objects alone do
not establish that format or credit reads. Truncation notices are consumed only
from top-level attachment records. A recognized Claude transcript containing only
text or Bash calls is incomplete, not compliant. Empty files, wholly unrecognized formats, invalid
records, Codex envelopes, and mixed Claude/Codex transcripts are undetermined
(exit 2). Codex exec input and text output do not supply supported typed read
spans here; shell commands, quoted JSON and summaries are not interpreted as
read evidence. The dispatch hook intentionally allows undetermined checks with
an explicit UNVERIFIED advisory. This is uncertainty, not verified compliance
or stronger enforcement. Existing Claude request/range and truncation-notice
rules remain; this check does not independently validate every tool result.

For a runtime check, pass the calling session's actual harness transcript with
`--transcript PATH`. Without that option, the standalone verifier still chooses
the newest transcript in this checkout's Claude transcript directory. That
legacy discovery is advisory and cannot establish the identity or reading
coverage of a calling Codex session or another concurrent seat. The ingestion
marker instead requires an explicit caller path:
`bash scripts/mark-briefing-ingested.sh --transcript PATH`. Without that path it
prints UNDETERMINED / UNVERIFIED and never samples a peer transcript. Its
advisory check uses the generated briefing's selected topics; an explicitly set
`PHYSPROOF_DOC_TOPICS` must agree with that scope. Missing or ambiguous scope,
unsupported transcripts and verifier failures remain unverified. The timestamp
and strategy/session-start events still occur; this advisory does not grant
dispatch permission or predict a later check with different inputs.
`--verify` remains a separate read-only liveness check. Neither the timestamp
nor liveness handshake certifies reading. Do not translate or author a
replacement transcript to make a session appear compliant.

AGENTS.md contains the core rules; CLAUDE.md points there. PROJECT-CONTEXT.md
retains anchor background. The full docs inventory is still used by the language
and evidence audits. Historical journals remain unchanged even where they quote
the superseded reading rule.
