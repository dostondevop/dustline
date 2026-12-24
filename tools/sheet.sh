#!/bin/bash
# sheet.sh out cols w h files...
cd /d/zero-hour/shots; o=$1; c=$2; w=$3; h=$4; shift 4
in=(); f=""; l=""; n=0
for x in "$@"; do in+=(-i $x.jpg); f+="[$n:v]scale=$w:$h[a$n];"; l+="$([ $n -gt 0 ] && echo '|')$(((n%c)*w))_$(((n/c)*h))"; n=$((n+1)); done
s=""; for i in $(seq 0 $((n-1))); do s+="[a$i]"; done
ffmpeg -y -loglevel error "${in[@]}" -filter_complex "$f${s}xstack=inputs=$n:layout=$l:fill=black" -frames:v 1 -q:v 3 $o.jpg
