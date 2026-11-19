#!/usr/bin/env bash
# Final measurement run: every META JSON from the committed script at HEAD, on byte-identical copies.
cd /home/mischa/projects/PhysProof-worktrees/claude-atlas-size-report-2026-11-19 || exit 9
D=META/claude-atlas-size-report-2026-11-19
ZP=/home/mischa/projects/PhysProof/.venv/atlas-compression/bin/python
T=scripts/atlas-size-report.py
MAIN=.scratch-work/atlas-main
W3=.scratch-work/atlas-w3
FAM="STRB+STRO,EOFF+ETGT,SOFF+STGT,POLR,DPTH+HGHT+REGN+CLUS+MODL+KIND+STAT+TRST+FLAG+LOC+FANI+FANO+BRTH+PROV+LINE+NAME,EMPR+EMPQ+EMPP+EMPX,MNAM+MFIL+MREG+MCLU+MPOS+MCNT+MTIR+MPHS+MBRT+MLST+MOFF+MEOF+METG+MEWT,CNAM+CREG+CANG+CCNT+COFF+RNAM+RSLG+RGLS+RANG+RCNT+ROFF+RING"
LOG=.scratch-work/measure_final.log
run() {
  local out="$1"; shift
  local t0; t0=$(date +%s)
  python3 "$T" "$@" > "$out" 2> ".scratch-work/$(basename "$out").stderr"
  local rc=$?
  echo "rc=$rc $(( $(date +%s) - t0 ))s python3 $T $*" >> "$LOG"
}
{ echo "HEAD $(git rev-parse HEAD)"; echo "script sha256 $(sha256sum "$T" | cut -c1-64)"; date -u +%FT%TZ; } > "$LOG"
run $D/summary-main-39d4c5ba85c8.json summary $MAIN --top 60 --json
run $D/summary-w3-13ef9987ec32.json summary $W3 --top 60 --json
# --budget-target is the build at --base (main), before the declaration delta. The first run passed $W3,
# which already holds the delta and so double-counted it; the repair round reran this one line alone,
# with the same script sha256, logging to .scratch-work/repair/estimate-rerun.log.
run $D/estimate-d1e7780fc-2bba46ffd.json estimate --base d1e7780fc --head 2bba46ffd --against $W3 --measured $MAIN $W3 --budget-target $MAIN --json
run $D/compressor-main-39d4c5ba85c8.json compressor $MAIN --zopfli-python $ZP --json &
run $D/compressor-w3-13ef9987ec32.json compressor $W3 --zopfli-python $ZP --json &
wait
run $D/delta-main-w3.json delta $MAIN $W3 --module-list $D/wave3-modules.txt --reproduce zlib,zlib+7z,producer --zopfli-python $ZP --json
run $D/delta-main-w3-wave2group.json delta $MAIN $W3 --module-list $D/wave2-modules.txt --json
run $D/marginal-w3-zlib.json marginal $W3 --mode zlib --jobs 4 --json
run $D/marginal-w3-zlib7z.json marginal $W3 --mode zlib+7z --jobs 6 --json
run $D/marginal-w3-families-zlib7z.json marginal $W3 --mode zlib+7z --sections "$FAM" --jobs 6 --json
run $D/marginal-main-families-zlib7z.json marginal $MAIN --mode zlib+7z --sections "$FAM" --jobs 6 --json
run $D/marginal-w3-families-producer.json marginal $W3 --mode producer --zopfli-python $ZP --sections "$FAM" --jobs 6 --json
run $D/marginal-w3-producer.json marginal $W3 --mode producer --zopfli-python $ZP --jobs 6 --json
date -u +%FT%TZ >> "$LOG"
echo DONE >> "$LOG"
