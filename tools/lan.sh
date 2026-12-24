#!/bin/bash
# lan.sh <people> <secs> <units each> <map> : one host and people-1 joined copies on this PC, no window
P=$1; S=$2; N=$3; M=$4; cd /d/zero-hour/tmp; rm -f l_*.txt "$APPDATA"/Dustline/lan_[0-9].var
for i in $(seq 0 $((P-1))); do r=join; [ $i = 0 ] && r=host; nice -n 10 bash ../run.sh $((S+50)) --headless --path . -- test=lan role=$r id=$i people=$P secs=$S n=$N map=$M ${EXTRA:-} $([ "$i" = "${LEAVER:-x}" ] && echo quit=10) > l_$i.txt & done; wait
for i in $(seq 0 $((P-1))); do grep -v "BUG\|unref\|leaked\|Paged" l_$i.txt | head -${H:-14}; done
