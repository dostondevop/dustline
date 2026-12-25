#!/bin/bash
# t.sh [match args]... : compile check, then the four rule parts and any matches side by side at low priority
H=${H:-30}; bash /d/zero-hour/c.sh | tee /d/zero-hour/tmp/c.txt; grep -q "bad=0" /d/zero-hour/tmp/c.txt || exit 1
cd /d/zero-hour/tmp; rm -f t_*.txt; for p in 1 2 3 4; do nice -n 10 bash ../run.sh 100 --headless --path . -- test=rules part=$p > t_a$p.txt & done
n=1; for m in "$@"; do nice -n 10 bash ../run.sh 100 --headless --path . -- $m > t_b$n.txt & n=$((n+1)); done; wait; for f in t_*.txt; do head -$H $f; done
