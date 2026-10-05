# Offline probe of THEIRS2 emitter in the scratch tree. No .env, no DASH vars, git discovery blocked.
U=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand2/X1b
T=${TREE:-$U/tree}
EM=scripts/emit.sh
E="env -i PATH=$PATH HOME=$HOME GIT_CEILING_DIRECTORIES=$U"
cd $T
rm -rf $T/JOURNAL $T/.session-number $T/.emit-queue $T/.activity-log.lock
echo "== case 1: no .session-number, no vars, type=note"
$E bash $EM note t1 "hello one" ; echo "rc=$?"
echo "== case 2: .session-number=913, no vars (what this seat records today)"
echo 913 > $T/.session-number
$E bash $EM strategy t2 "hello two" ; echo "rc=$?"
echo "== case 3: telemetry types (daemon path): context / inverter / limits"
$E bash $EM context "" "100/1000" ; echo "rc=$?"
$E bash $EM inverter "" '{"pv":1}' ; echo "rc=$?"
$E bash $EM limits "" "5h:1/100/0,7d:1/100/0,ts:1" ; echo "rc=$?"
echo "== case 4: explicit identity via env"
$E PHYSPROOF_AGENT="Claude Fable" PHYSPROOF_SESSION_ID=917 PHYSPROOF_INVESTIGATION_ID=merge-s913 bash $EM strategy t4 "hello four" ; echo "rc=$?"
echo "== case 5: flags instead of env"
$E bash $EM strategy t5 "hello five" 2 --session 913m --agent "Claude Fable" ; echo "rc=$?"
echo "== case 6: empty message (old emitter: exit 0)"
$E bash $EM pipeline_step t6 "" ; echo "rc=$?"
echo "== case 7: bad session id in env"
$E PHYSPROOF_SESSION_ID="913 m" bash $EM note t7 "hello seven" ; echo "rc=$?"
echo "== case 8: message containing ESC control char"
$E bash $EM note t8 "$(printf 'esc \033[1m bold')" ; echo "rc=$?"
echo "== archive tree"
find $T/JOURNAL -type f | sort | sed "s|$T/||"
echo "== archived payloads"
for f in $(find $T/JOURNAL/events -name '*.json' | sort); do python3 -c "
import json,sys; e=json.load(open(sys.argv[1])); print(sys.argv[1].split('JOURNAL/')[1].rsplit('/',1)[0], {k:e.get(k) for k in ('type','channel','session_id','investigation_id','agent','attribution','timestamp','branch','git_hash')})" $f; done
echo "== activity.log"; cat $T/JOURNAL/activity.log
