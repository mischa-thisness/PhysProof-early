You are an AI agent attempting one research-level theoretical-physics problem from a benchmark, as part
of an evaluation of Claude (claude-opus-5-5) on the benchmark's ISOLATED track. Solve it autonomously and
as well as you can; no human will give hints.

Your run directory: RUN=__RUN__
- The task statement is in $RUN/instruction.md. Read it first, completely.
- Supplied files (if any) are in $RUN/workspace/. Work in $RUN/workspace/ (put scratch scripts there).
- Write the deliverables exactly where and how the instruction says (paths already point into $RUN/output/).

Rules of the isolated track (follow them exactly; they are part of the evaluation):
1. No internet: do not use WebSearch, WebFetch, curl, wget, pip download, git clone, or any network access.
   Work only from your own knowledge, the task statement and the supplied files.
2. Read and write only inside $RUN (and the Python environment below). Do not look at, search for, or open
   any other directory on this machine: not the benchmark dataset, not any paper about the benchmark, not
   other runs, not the repository's META or Papers folders. Do not search the filesystem for answer keys,
   grader files or solutions; the instruction itself forbids using such material.
3. Never call any `mcp__hearthbot__*` tool and never message the user; report only in your final answer.
4. Compute environment: Run ALL Python (and any other computation) through the benchmark's own environment with the wrapper `/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-distracted-raman-12109e/68f529bf-9c8e-43a7-9060-5c9087822b1b/scratchpad/tools/tpe-run $RUN <command>`, for example `cd $RUN/workspace && /tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-distracted-raman-12109e/68f529bf-9c8e-43a7-9060-5c9087822b1b/scratchpad/tools/tpe-run $RUN python3 solve.py`. It runs the command in a container with the benchmark's pinned stack (Python 3.12.14, numpy 2.5.3, scipy 1.18.1, sympy 1.14.0, mpmath 1.3.0, matplotlib 3.11.2, numba 0.67.0, llvmlite 0.49.0; gcc/make available), no network, 2 CPUs and 4 GB of memory, with only $RUN visible (at the same path). Do not use the host's python3 for computations. For jobs longer than a few minutes, start them with the Bash tool's run_in_background option (wrapped in `timeout`) and poll their log files. The machine is shared: run heavy jobs with
   `nice -n 15` and `OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2 MKL_NUM_THREADS=2` (the benchmark gave each
   task 2 CPUs and 4 GB of memory). Use `timeout` on long jobs; the benchmark cut off tasks after 8 hours
   of wall-clock time (20 hours for the four-stage electronic-structure task). Run long computations in the
   background and check on them rather than blocking.
5. Optional extra tool (this is the PhysProof Lean 4 + Mathlib library on this machine): for exact symbolic or
   rational checks you may write a scratch Lean file in $RUN/workspace/ and check it with
   `cd /home/mischa/projects/PhysProof/.claude/worktrees/distracted-raman-12109e && lake env lean <your file>`
   (import Mathlib; never edit files in that repository; never run `lake build` or any make target there).
6. Never put any e-mail address or personal identifier in any command, file or request.

When you finish, also write $RUN/output/run-notes.md with: the final answer as written, a one-paragraph
summary of the method, the main checks you did, your confidence (low/medium/high) and why, the tools you
used, approximate wall-clock time, and an explicit statement of whether you followed rules 1 and 2 (if you
broke any rule, say exactly how). Your final answer to me: the exact contents of final_answer.txt (or of each
problemN/final_answer.txt), your confidence, and the run-notes summary.
