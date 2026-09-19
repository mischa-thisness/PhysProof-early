#!/bin/bash
P=/tmp/claude-1000/-home-mischa-projects-PhysProof/710e9aae-01fb-434a-830c-2541e5a2ff92/scratchpad/pm905
WT=/home/mischa/projects/PhysProof/.claude/worktrees/wf_89134ad6-d22-1
cd "$P" || exit 2
for m in mutants/*.js; do
  n=$(basename "$m" .js)
  timeout 300 node build.mjs "$WT" "bundles/$n.mjs" "$m" || echo "BUILD FAIL $n"
done
md5sum bundles/*.mjs
