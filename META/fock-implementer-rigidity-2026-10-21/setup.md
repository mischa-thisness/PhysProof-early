# Fock implementer rigidity investigation

Owner: Codex Fock implementer rigidity worker. No assigned session.

Reviewed dependency: `550614612582d00b1581af2b438aff08ae0389d2`, the signed Fock cyclicity submission. The new support module uses its exact finite-word cutoff closure and pure-tensor APIs. This explicit dependency is the starting revision, rather than unrelated origin/main. Origin/main was separately observed at `85c4d81a79765e098c7f06a4ebec0b32e4982553`.

Exact atomic claim: new FockImplementerRigidity.lean and this META directory; dependency task axiom-fock-cyclicity-2026-10-21. Private writable COW `.lake` copied from the completed dependency worktree, then setup-worktree.sh checked. No lifecycle, source edits in peer files, canonical report regeneration, integration, or publication. Gemini Validation ownership remains reserved.

Goal: derive one-particle norm rigidity from a bounded Fock implementer preserving vacuum and transporting actual Segal words. The key bound uses arbitrarily high repeated tensor powers and their factorial norm; it is stronger than a direct one-particle operator-norm bound. Full unitarity requires an additional complex-inner-product/second-quantization bridge and is not asserted by the initial lemmas.
