#!/bin/bash
# All notes in one file, to attach to a new session.  tools/onedoc.sh OUT.md
cd "$(dirname "$0")/.." || exit 1; O=${1:?file}
part() { printf '\n\n---\n\n# %s\n\n' "$1"; tr -d '\r' < "$2" | awk '/^```/ { f = !f } !f && /^# / { $0 = "#" $0 } { print }'; }
{	echo "# DUSTLINE: everything about the project"; echo; echo "Made on $(date +%d.%m.%Y) from version $(git log -1 --format=%h) of the repository \`dostondevop/dustline\`, branch \`master\`."; echo
	tr -d '\r' < docs/NEW-SESSION.md
	part "Part 1: Handover" docs/HANDOVER.md; part "Part 2: What the videos teach" docs/VIDEO-NOTES.md; part "Part 3: What the player asked for" docs/REQUEST.md
	printf '\n\n---\n\n# Part 4: How to play\n\n```text\n'; tr -d '\r' < docs/HOW-TO-PLAY.txt; printf '```\n'
	part "Part 5: All armies, units and prices" docs/ARMIES.md; part "Part 6: The original game" docs/ZERO-HOUR.md; part "Part 7: How the rules of the original work" docs/findings.md
} > "$O"; ls -la "$O"
