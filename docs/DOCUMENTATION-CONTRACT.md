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

AGENTS.md contains the core rules; CLAUDE.md points there. PROJECT-CONTEXT.md
retains anchor background. The full docs inventory is still used by the language
and evidence audits. Historical journals remain unchanged even where they quote
the superseded reading rule.
