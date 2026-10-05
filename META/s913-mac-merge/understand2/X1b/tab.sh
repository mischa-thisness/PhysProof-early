cd /home/mischa/projects/PhysProof; W=/home/mischa/projects/.physproof-merge-s913
FILES="scripts/emit.sh scripts/emit-heartbeat.sh scripts/emission-schema.py scripts/compose-briefing.py scripts/journal-quality.py scripts/retrospective.py scripts/generate-auto-journal.py scripts/extract-carryforward.py scripts/push-dashboard.sh scripts/refresh-dashboard-metrics.sh scripts/sync-heartbeats.sh scripts/deploy-dashboard.sh scripts/envcheck.sh scripts/backup-offsite.sh scripts/session-vitals.py scripts/axiom-dependency-matrix.py scripts/build-progress-observatory.py .gitignore tests/envcheck-wrapper-regression.sh .githooks/post-commit"
echo "file | BASE..T1 | T1..T2 | BASE..OURS | wt==T2 | wt==OURS"
for f in $FILES; do
 a=$(git diff --numstat 93871365e bcf4c0c76 -- $f | awk '{print "+"$1"/-"$2}')
 b=$(git diff --numstat bcf4c0c76 39e63df19 -- $f | awk '{print "+"$1"/-"$2}')
 c=$(git diff --numstat 93871365e fa82c1040 -- $f | awk '{print "+"$1"/-"$2}')
 h=$(git hash-object $W/$f 2>/dev/null); t=$(git rev-parse 39e63df19:$f 2>/dev/null); o=$(git rev-parse fa82c1040:$f 2>/dev/null)
 echo "$f | ${a:--} | ${b:--} | ${c:--} | $([ "$h" = "$t" ] && echo Y || echo N) | $([ "$h" = "$o" ] && echo Y || echo N)"
done
