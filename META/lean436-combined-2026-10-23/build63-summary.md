# Full-build failure inventory and hydrogen proof repair

The first complete combined wrapper build, build62, finished with exit 1 after 88.757 seconds at `eabea5e3fc8216bd6639b0f24c7e11c2f51c6212`. All 913 fingerprint inputs and HEAD remained unchanged: 909 project Lean modules and four toolchain/dependency/wrapper inputs. The default root import graph reaches every project module; failed targets and their dependents are not passing compilation evidence.

Five direct failing modules were identified: GapCorrectnessStructure, WilsonLinkInteraction, WilsonLinkRectangle, ElectroweakHiggs and HydrogenRecoilTest. The first four are assigned to isolated workers. Raw failure logs are retained.

HydrogenRecoilTest now removes only the redundant `dsimp [CoulombFiniteMass.massRatioBox]` after `constructor` in `hydrogen_mass_input`. The constructor already unfolds the proposition, so the new compiler rejects that subsequent no-progress simplification. The same two inequalities are proved by the same `linarith` call from the same measurement bounds. No statements, measured values, definitions, options, admissions or guards change.

Its targeted wrapper build63 passed 18,225 jobs in 35.915 seconds, with all source/configuration fingerprints and HEAD unchanged throughout. This is local incremental compilation; it does not replace the pending complete-build rerun.

The native ScanChecks target has separately passed its actual full computation in 6,655.643 seconds. After exact source/import/artifact correspondence checks, eight artifacts were privately transferred into combined. Build61 accepted their Lake trace in 4.525 seconds without modifying the source, olean or HEAD. That acceptance reuses the recorded computation and is not a new native replay.
