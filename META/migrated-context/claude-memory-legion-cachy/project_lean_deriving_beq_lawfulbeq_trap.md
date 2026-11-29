---
name: lean_deriving_beq_lawfulbeq_trap
description: "s763 Lean gotcha — `deriving BEq` shadows instBEqOfDecidableEq, which is the only BEq instance carrying LawfulBEq, so `Decidable (x ∈ l)` stops synthesizing and every list-membership `decide` fails"
metadata: 
  node_type: memory
  type: project
  originSessionId: eb47d0b1-cae1-443d-a73f-ab2987512ac9
  modified: 2026-07-30T02:54:32.766Z
---

**s763** — five `failed to synthesize Decidable (… ∈ …)` errors in a row on a
brand-new module, diagnosed only by writing a throwaway probe file.

**The trap.** On an inductive, writing

```lean
deriving DecidableEq, Repr, Inhabited, BEq
```

installs a *derived* `BEq` instance that **shadows** `instBEqOfDecidableEq`. Only
the latter has a `LawfulBEq` instance, and `Decidable (x ∈ l)` for `List` is
found via `instDecidableMemOfLawfulBEq`. So deriving `BEq` silently kills
`decide` on every list-membership goal — including `∉`, `⊆`, and any `∀ e ∈ l`
whose body mentions membership.

**The fix.** Do **not** derive `BEq`. Derive `DecidableEq, Repr, Inhabited` and
let `BEq` come through from `DecidableEq`:

```lean
deriving DecidableEq, Repr, Inhabited
-- NOTE: BEq deliberately NOT derived — deriving it shadows instBEqOfDecidableEq,
-- the only BEq instance carrying LawfulBEq, without which Decidable (x ∈ l)
-- does not synthesize.
```

`==` in `List.filter` predicates still works afterwards, so nothing is lost.

**Diagnostic tell.** `simp` closes the membership goal but `decide` does not.
That asymmetry is the signature — `simp` goes through `List.mem_cons` and never
needs the instance.

**Note the contrast with `ChiangTest.lean`**, which *does* derive `BEq` and is
fine, because it only ever uses `==` inside `List.filter` and never needs
membership decidability. So the trap only fires when a module mixes both.

Toolchain at the time: `leanprover/lean4:v4.30.0-rc1`.

Related: [[common_model_cognition_2026_07_29]], [[docstring_is_a_proposition]]
