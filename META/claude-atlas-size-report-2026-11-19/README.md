# Atlas size report: what the 1 MiB transport holds, and what waves 2 and 3 cost

Session 1062, 2026-11-19. Measured numbers for Mischa's pending decision between raising the atlas
budget and compressing harder. Nothing here recommends either, and nothing was changed: no budget,
no compressor, no atlas script, no stored data. The numbers below are read by `tools/render-readme.py`
from the JSON files beside this README, which `scripts/atlas-size-report.py` wrote. The exceptions are
the gate-run table (`tools/gate-runs.py`, from the gate logs), the build-source commits
(`tools/build-sources.py`, from each manifest, into `build-sources.json`), the tool versions, the commit
times quoted from `git log`, and the 1,255 raw keyword count (a receipt check).

## Inputs

| build | where | built from (manifest `sources.gitHead`) | generated | nodes | bin | stored .bin.gz |
|---|---|---|---|---|---|---|
| `39d4c5ba85c8` (main before waves 2-3) | main checkout `.proof-atlas` | `d1e7780fc` | 2026-11-16T03:50:20.304600+00:00 | 38,878 | 4,938,572 | 943,305 |
| `13ef9987ec32` (wave-3 landing) | loop worktree `.proof-atlas` (gates6) | `ec9d45d7c` | 2026-11-19T06:04:15.041657+00:00 | 41,953 | 5,321,728 | 1,014,098 |

Both were copied byte for byte (sha256 in the receipt) to untracked scratch before measuring, because the
loop's next gate run overwrites its `.proof-atlas`. Decoded counts equal each manifest's counts (True, True),
and header + directory + padding + sections equals the container length in both (True, True).

## Which compressor made each run

The builder's `compress_atlas_gzip` keeps the smallest of its zlib candidates, three 7-Zip runs
(30 s timeout each) and, above 768 KiB, one optional Zopfli run (120 s timeout). The tool reruns that
function on the retained bins in three modes that differ only in which external tools it may reach:

| build | zlib only | zlib + 7-Zip | + Zopfli | stored | reproduced byte for byte by |
|---|---|---|---|---|---|
| `39d4c5ba85c8` | 1,000,579 | 951,986 | 943,305 | 943,305 | zlib + 7-Zip + Zopfli (winner: zopfli) |
| `13ef9987ec32` | 1,074,995 | 1,022,959 | 1,014,098 | 1,014,098 | zlib + 7-Zip + Zopfli (winner: zopfli) |

Tools on this host: 7-Zip 26.06, Zopfli 0.2.3.post1 (the main checkout's `.venv/atlas-compression`),
Python zlib 1.3.1.zlib-ng. Outputs are deterministic for fixed tools; the 7-Zip and Zopfli sizes above
matched an earlier exploratory run exactly.

The gate runs' bins were not retained, so their compressor can only be inferred from the script
that ran them. The producer logs nothing when Zopfli succeeds or is absent, and the loop worktree
has no `.venv/atlas-compression` (checked now: absent), so a run without
`PHYSPROOF_ATLAS_ZOPFLI_PYTHON` could not have used Zopfli. Whether its 7-Zip runs finished inside
their 30 s timeout is not logged either.

| gate run | script | Zopfli env set | hash | nodes | stored .bin.gz | budget |
|---|---|---|---|---|---|---|
| gates-1115-pre | (not found) | ? | 3161e8f688f7 | 38,742 | 973,771 | pass |
| gates-1115 | gates.sh | no | b57c04649ac7 | 38,878 | 951,986 | pass |
| gates-1118-pre | gates2.sh | yes | 2346937bfffb | 40,338 | 1,012,520 | pass |
| gates-1118-final | gates3.sh | no | c9605a7851af | 40,551 | 1,016,840 | pass |
| gates-1119-land | gates4.sh | no | 24ecc37ca063 | 40,708 | 1,009,975 | pass |
| gates-1119-w3pre | gates5.sh | no | (not written) | (not logged) | 1,049,336 | HARD FAIL |
| gates-1119-w3land | gates6.sh | yes | 13ef9987ec32 | 41,953 | 1,014,098 | pass |

`gates-1115` (b57c04649ac7, no Zopfli) logged 951,986 B for 38,878 nodes; main's bin under zlib + 7-Zip gives
951,986 B for the same node count. The two bins have different hashes, so this agreement is
recorded, not explained.

## Bytes per node

Same-mode slopes on the two retained builds (+3,075 nodes, main to wave 3):

| mode | main | wave 3 | delta | B per node | wave-3 headroom under 1,048,576 B |
|---|---|---|---|---|---|
| zlib only | 1,000,579 | 1,074,995 | 74,416 | 24.2 | -26,419 |
| zlib + 7-Zip | 951,986 | 1,022,959 | 70,973 | 23.081 | 25,617 |
| zlib + 7-Zip + Zopfli | 943,305 | 1,014,098 | 70,793 | 23.022 | 34,478 |

Compressors differ in level (the same wave-3 bin is 1,074,995 B under zlib only and 1,014,098 B with Zopfli),
much less in slope (23.022 to 24.2 B per node). At the measured slope, the Zopfli headroom is about 1,498 nodes
and the 7-Zip-only headroom about 1,110 nodes. Without both 7-Zip and Zopfli, the wave-3 bin is already
26,419 B over the budget, so the budget verdict also depends on 7-Zip finishing inside its 30 s timeout.
A second, separate ceiling: node indices are u16 and the builder fails at 65,535 nodes; the wave-3
build has 23,581 nodes of index headroom.

Steps between consecutive gate runs (stored sizes, compressor as inferred above):

| from | to | nodes | stored gz | B per node | Zopfli env (from / to) |
|---|---|---|---|---|---|
| gates-1115-pre | gates-1115 | +136 | -21,785 | -160.2 | ? / no |
| gates-1115 | gates-1118-pre | +1,460 | +60,534 | 41.5 | no / yes |
| gates-1118-pre | gates-1118-final | +213 | +4,320 | 20.3 | yes / no |
| gates-1118-final | gates-1119-land | +157 | -6,865 | -43.7 | no / no |
| gates-1119-land | gates-1119-w3land | +1,245 | +4,123 | 3.3 | no / yes |

Only steps with "no / no" share a compressor class, and even then a 7-Zip timeout could differ.
These steps run from negative to above 40 B per node. The "non-Zopfli marginal of about 31.6 B per
node" in this task's premise is (1,049,336 - 1,009,975) / 1,245: gates-1119-w3pre against
gates-1119-land with the wave-3 landing's node count. It does not measure a compressor property:

- gates-1119-w3pre hard-failed before writing, so its bin is gone and its node count was never logged;
  1,245 assumes it had the landing's 41,953 nodes.
- No mode reproduces 1,049,336 B from the landing bin 13ef9987ec32 (zlib only 1,074,995, zlib + 7-Zip 1,022,959),
  so w3pre was a different bin. Its log time (22:25 local) precedes the wave-3 round-2 fix commits
  (22:40-22:50) and merges (22:38-22:55).
- On the retained builds the no-Zopfli slope is 23.081 B per node (zlib + 7-Zip), next to 23.022 with Zopfli.

Bytes per node is an aggregate, not a per-declaration constant. Adding 3,075 nodes rewrote the layout row
(POLR) of 38,651 of the 38,661 declarations both builds share (stars and plates not compared), and moved the
module and string-table indices (MODL, NAME) of 35,469: new modules and names enter ordered tables, so
later indices shift.

## Where the bytes go (wave-3 build)

Leave-one-family-out: zero a family's sections, rewrite their CRCs so the producer keeps the same block
boundaries, recompress, and subtract. Zero bytes still cost a little, so each marginal slightly
understates; marginals overlap, so they do not add up to the total.

| family | raw bytes | marginal, zlib + 7-Zip | marginal, + Zopfli | zlib + 7-Zip marginal on main | growth |
|---|---|---|---|---|---|
| strings (names, files, labels) | 2,583,847 | 365,966 | 357,105 (7z) | 340,696 | +25,270 |
| declaration edges | 520,402 | 183,598 | 182,554 | 170,589 | +13,009 |
| other node attributes (16 sections) | 1,132,731 | 164,487 | 161,245 | 154,010 | +10,477 |
| star (bedrock) edges | 678,604 | 141,436 | 140,745 | 131,455 | +9,981 |
| layout coordinates | 167,812 | 131,913 | 131,216 | 121,580 | +10,333 |
| module tables (14 sections) | 66,860 | 20,364 | 19,722 | 19,434 | +930 |
| empirical layer (4 sections) | 167,812 | 5,688 | 5,594 | 5,302 | +386 |
| clusters, regions, rings | 2,176 | 1,695 | 1,553 | 1,693 | +2 |

Full sizes: zlib + 7-Zip 1,022,959 B (winner 7z), with Zopfli 1,014,098 B (winner zopfli). A family marked with a winner
in parentheses dropped the variant below the 768 KiB Zopfli trigger, so its variant was packed by another
candidate and that marginal mixes in the compressor switch.

Top single sections (leave-one-section-out):

| section | raw bytes | standalone gzip-9 (estimate) | marginal, zlib only | marginal, zlib + 7-Zip | marginal, + Zopfli |
|---|---|---|---|---|---|
| STRB | 2,404,687 | 338,937 | 336,844 | 314,223 | 305,362 (7z) |
| ETGT | 352,586 | 159,351 | 157,585 | 150,929 | 150,061 |
| POLR | 167,812 | 137,464 | 135,540 | 131,913 | 131,216 |
| STGT | 510,788 | 113,950 | 112,836 | 105,890 | 105,458 |
| STRO | 179,160 | 54,117 | 53,910 | 51,612 | 51,286 |
| LINE | 83,906 | 42,109 | 42,055 | 41,698 | 41,360 |
| SOFF | 167,816 | 36,920 | 36,324 | 35,550 | 35,202 |
| EOFF | 167,816 | 34,137 | 33,628 | 32,610 | 32,343 |
| LOC | 83,906 | 28,199 | 27,812 | 27,511 | 25,558 |
| DPTH | 41,953 | 19,984 | 19,571 | 18,608 | 18,453 |
| FANO | 83,906 | 20,617 | 20,067 | 18,430 | 18,029 |
| HGHT | 41,953 | 18,707 | 18,275 | 17,461 | 17,272 |
| FANI | 83,906 | 20,096 | 19,751 | 17,403 | 17,042 |
| FLAG | 41,953 | 6,325 | 6,254 | 7,134 | 5,764 |

Sum of single-section marginals versus the full size: zlib only 1,068,626 of 1,074,995; zlib + 7-Zip 1,013,412 of 1,022,959;
with Zopfli 997,484 of 1,014,098. Every zero-filled variant kept the producer's section boundaries: True, True, True.

## What waves 2 and 3 added

- Nodes +3,075, declarations +3,075, modules +55, edges +11,706, star edges +18,065.
- 55 new modules carry 3,074 nodes; 1 existing module changed by +1 (PhysProof.Validation.Omnibus). Module deltas sum to the
  declaration delta: True.
- Wave 3 (25 of 25 listed modules found): 1,244 nodes, 4,844 edges, 7,639 star edges, 69,321 name bytes, 152,755 raw bytes.
- Wave 2 (30 of 30 listed modules found): 1,830 nodes, 6,805 edges, 10,532 star edges, 100,021 name bytes, 220,705 raw bytes.
- Raw container growth 383,156 B; largest section growth: STRB +175,824, STGT +36,130, ETGT +23,412, STRO +12,740.
- Stored gzip growth 70,793 B, 23.022 B per node, across two Zopfli runs.
- Private declarations: 2,240 flagged, 324 stored under mangled `_private.` names (wave-3 build; main 2,217 and 324).

Largest new modules by nodes:

- PhysProof.Validation.ParticlePhysics.QCDTwoLoopRunning: 145
- PhysProof.Validation.QuantumInfo.MagicStateDistillationThreshold: 124
- PhysProof.Validation.ParticlePhysics.MuonicHydrogenProtonRadius: 111
- PhysProof.Validation.CosmologyGravity.SchwarzschildPerihelionDarwin: 93
- PhysProof.Validation.ParticlePhysics.WMassRadiativeWindow: 90
- PhysProof.Validation.CondensedMatter.AluminumPippardPenetration: 89
- PhysProof.Physics.QFT.Constructive.WilsonTemporalGaugeCovariance: 86
- PhysProof.Algebra.LieGroup.SpecialUnitaryAdjoint: 84

## Pre-build estimate, calibrated

`estimate --base d1e7780fc --head 2bba46ffd` counts declarations with the builder's own `KEYWORD_RE`
after blanking comments, over `PhysProof/*.lean`. Both ends are recorded commits. Main's manifest records
`sources.gitHead` d1e7780fc; the wave-3 manifest records ec9d45d7c, and 0 `PhysProof/*.lean` files change from ec9d45d7c to 2bba46ffd
(56 change from d1e7780fc to 2bba46ffd). Only whether each builder's working tree was clean is unrecorded.


- 56 files, declaration delta +3,073 (atlas declaration delta +3,075); 306 `example` blocks seen and not counted;
  3 notation-like commands seen and not counted.
- Against the wave-3 build, per module: 56 modules matched, 3,109 keywords against 3,111 atlas nodes, difference
  histogram {"0": 55, "2": 1}.
- The 25 wave-3 modules: 25 matched, 1,244 keywords, 1,244 atlas nodes, every module exact: True.
- PhysProof.Analysis.RealComplexL2Jentzsch: 63 keywords, 65 atlas nodes, 2 notation-like command(s).
- PhysProof.Validation.ParticlePhysics.AlphaFromElectronGMinus2: 52 keywords, 52 atlas nodes, 1 notation-like command(s).
  In RealComplexL2Jentzsch the two `local notation` lines each elaborate to one auxiliary
  `_aux_..._macroRules_...` declaration, which the atlas keeps as an `other` node (decoded by name and line).
  The `local macro` tactic in AlphaFromElectronGMinus2 added no node. So notation-like commands are a
  stated blind spot of the count, not a fixed surcharge.
- Without comment blanking the same regex counts 1,255 keyword lines in the 25 wave-3 files (docstrings and
  commented-out code), 11 more than the atlas holds.
- Budget projection from main (`--budget-target` is the build at `--base`, before the delta): main's
  headroom 105,271 B minus 3,073 declarations × 23.022 B per node (70,747 B) projects 34,524 B of headroom after the
  delta; the wave-3 build measures 34,478 B. This check is in-sample: the rate comes from this same
  transition, so the 46 B gap tests only the declaration count (3,073 keywords against 3,075 atlas
  declarations), not the rate. The first stored run of the estimate passed the wave-3 build as
  `--budget-target`, which subtracts the delta a second time from a build that already holds it.

## Reproduce

```sh
T=scripts/atlas-size-report.py; ZP=/home/mischa/projects/PhysProof/.venv/atlas-compression/bin/python
python3 $T summary <dir> --json
python3 $T compressor <dir> --zopfli-python $ZP --json
python3 $T delta <main dir> <w3 dir> --module-list wave3-modules.txt --reproduce zlib,zlib+7z,producer \
    --zopfli-python $ZP --json
python3 $T marginal <w3 dir> --mode zlib+7z --jobs 6 --json            # also --mode zlib, producer
python3 $T marginal <w3 dir> --mode producer --zopfli-python $ZP --sections 'STRB+STRO,...' --jobs 6 --json
python3 $T estimate --base d1e7780fc --head 2bba46ffd --against <w3 dir> --measured <main dir> <w3 dir> \
    --budget-target <main dir> --json
```

## Limits

- Bytes per node aggregates every change between two builds, including layout moves and text edits to
  existing nodes. The gate-run steps show how noisy it is; only the two retained builds give same-mode
  slopes, and that is one transition of 3,075 nodes, not a distribution over many.
- Gate runs other than the two retained builds are inferred, not re-measured.
- The estimate counts keyword lines. A declaration whose attribute list nests brackets (`@[a [b]]`) is
  missed, and declarations generated by keyword-free commands (notation, some macros) are not counted.
- Per-module raw bytes attribute node rows, edges, star edges and name strings exactly; they say nothing
  about how those bytes compress inside the shared stream.
