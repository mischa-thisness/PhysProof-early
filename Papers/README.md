# Papers

Paper sources and per-module HTML renders for the PhysProof project.

## Paper sources

Two actively-maintained papers, each with TeX + refs.bib + build.sh + compiled HTML:

- **`awareness/`** — *The Participatory Proof* (April 2026, session 257). Introduces the four-condition AWARENESS structural predicate and shows PhysProof satisfies it. Main Lean anchors: [`PhysProof/Foundations/Awareness/Core.lean`](../PhysProof/Foundations/Awareness/Core.lean), [`PhysProof/Foundations/Awareness/PhysProof.lean`](../PhysProof/Foundations/Awareness/PhysProof.lean). Companion figures in `awareness/figures/`. Published at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness).

- **`in-verse-elephant/`** — *The In-Verse Elephant, Compiled* (April 2026, session 306). A reply to Curt Jaimungal's *Reverse Elephant* plenary (Mind at Large, 15 April 2026). Compiles Jaimungal's four phenomena (Anamorphosis / Blocked / Cornucopia / Diagonalisation) plus the paper's in-reply fifth (Phantom) into a machine-checkable correspondence with the five-bucket honest-count classifier. Lean anchors in [`PhysProof/Foundations/Metatheory/`](../PhysProof/Foundations/Metatheory/): `RevElephantTaxonomy.lean`, `AwarenessRevElephantBridge.lean`, `SheafOfSorries.lean`, `HonestGaps.lean`.

## Per-module HTML renders

`modules/` contains ~184 `PhysProof_<Category>_<Module>_<Entity>.html` files, one per notable Lean declaration. These are auto-generated from the source tree by `scripts/export-papers-html.py` and provide citation-stable URLs for each formalized object. `modules/index.html` is the navigation page.

These files are regenerated on each session end; they are tracked in git as a way to carry the project's external-facing surface alongside the Lean source.

## Building a paper

```bash
cd Papers/awareness             # or in-verse-elephant
bash build.sh                   # LaTeX → HTML pipeline
```

Both papers have `Makefile` + `build.sh` + `refs.bib` + `main.tex` and render to `index.html` in their own subdirectory.

## Policy

The §8 *HonestGaps* admissions in the *In-Verse Elephant* paper (Is→Ought, Predicate→Extension, Vagueness-Ontological) are permanent sorrys by design. Any session that discharges one without a corresponding paper revision would falsify the framework. See [`PhysProof/Foundations/Metatheory/HonestGaps.lean`](../PhysProof/Foundations/Metatheory/HonestGaps.lean).
