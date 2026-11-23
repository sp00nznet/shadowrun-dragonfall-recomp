#!/bin/sh
# smoke2.sh REPO PREFSKEY EXE DATADIR NAME SECS SCALE
# New Game script with every wait scaled by SCALE (load tolerance); once the log shows the
# first map loading, in-game shots at +45/+75/+105 s. Prefs snapshot and restore.
R=$1; KEY=$2; EXE=$3; DATA=$4; N=$5; S=$6; K=$7
cd "$R" || exit 1
W=$(cygpath -m "$R/work"); LOG="$R/game/$DATA/output_log.txt"
MSYS_NO_PATHCONV=1 reg export "HKCU\\Software\\$KEY" "work/${N}_prefs.reg" /y >/dev/null 2>&1 && had=1 || had=0
rm -f "$LOG"
awk -v k=$K '/^wait /{ printf "wait %d\n", $2*k; next } { print }' tools/newgame-input.txt > work/${N}_feed.txt
(
  # wait for the main menu (content packs listed), then feed the script
  until grep -q "FileLoader switching to project" "$LOG" 2>/dev/null; do sleep 2; done; sleep 20
  cat work/${N}_feed.txt >> work/${N}_input.txt
  until grep -q "Load map file" "$LOG" 2>/dev/null; do sleep 2; done
  for t in 45 30 30; do sleep $t; echo "shot $W/${N}_map$t$(date +%S).png" >> work/${N}_input.txt; done
) &
FEED=$!
py -3 tools/hiddenrun.py --prefs "$KEY" --pref Settings.IsFullScreen=0 --pref Settings.ResolutionFullScreen=0 \
  --secs $S --out work/$N -- $EXE -force-d3d11 -screen-width 1280 -screen-height 720 | tail -1
kill $FEED 2>/dev/null
MSYS_NO_PATHCONV=1 reg delete "HKCU\\Software\\$KEY" /f >/dev/null 2>&1
[ $had = 1 ] && MSYS_NO_PATHCONV=1 reg import "work/${N}_prefs.reg" >/dev/null 2>&1
echo "prefs restored (existed before: $had)"
