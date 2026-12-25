#!/bin/bash
# Linux and cloud version of the test scripts. Needs `godot` 4.8 on the path; run from anywhere.
#   cloud.sh check                        compile check
#   cloud.sh test "test=match seed=3"...  the three rule parts plus any extra runs, side by side, no window
#   cloud.sh lan [people] [secs] [units] [map]
#   cloud.sh pic OUTDIR test=shots ...    pictures on a virtual screen (software drawing, slow)
#   cloud.sh models look [names,...]      build model files
#   cloud.sh icons look                   take the button pictures (after the models)
cd "$(dirname "$0")/.." || exit 1; O=${TMPDIR:-/tmp}/dustline; mkdir -p "$O"
quiet() { grep -vE '^$|^Godot|^OpenGL|^Vulkan|BUG|unref|leaked|Paged|V-Sync|set_use_vsync' | awk '!s[$0]++' | cut -c1-240 | head -"${LINES_MAX:-45}"; }
check() {
	timeout 100 godot --headless --path . --import >/dev/null 2>&1
	timeout 60 godot --headless --path . -s res://tests/check.gd > "$O/check.txt" 2>&1
	grep -A1 "SCRIPT ERROR" "$O/check.txt" | grep -v '^--' | paste - - | sed 's/SCRIPT ERROR: Parse Error: //;s/ *at: GDScript::reload//' | grep -vE "Could not (resolve|parse global)" | sort -u | head -30
	grep checked "$O/check.txt"; grep -q "bad=0" "$O/check.txt"
}
case $1 in
check) check ;;
test) shift; check || exit 1; rm -f "$O"/t_*; i=0
	for a in "test=rules part=1" "test=rules part=2" "test=rules part=3" "test=rules part=30" "test=rules part=31" "test=rules part=32" "test=rules part=33" "test=rules part=40" "test=rules part=41" "test=rules part=42" "test=rules part=43" "test=rules part=5" "test=rules part=6" "$@"; do i=$((i+1)); (timeout "${T:-110}" godot --headless --path . -- $a 2>&1 | quiet > "$O/t_$i") & done; wait; cat "$O"/t_* ;;
lan) P=${2:-8}; S=${3:-25}; N=${4:-100}; M=${5:-front}; rm -f ~/.local/share/Dustline/lan_[0-9].var "$O"/l_[0-9]
	for i in $(seq 0 $((P-1))); do r=join; [ $i = 0 ] && r=host; (timeout $((S+50)) godot --headless --path . -- test=lan role=$r id=$i people=$P secs=$S n=$N map=$M ${EXTRA:-} $([ "$i" = "${LEAVER:-x}" ] && echo quit=10) 2>&1 | quiet > "$O/l_$i") & done; wait; cat "$O"/l_[0-7] ;;
pic) D=$2; shift 2; mkdir -p "$D"; timeout "${T:-110}" xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --windowed --resolution 1920x1080 --audio-driver Dummy --disable-vsync -- "$@" "out=$D/" 2>&1 | quiet ;;
models) for k in 0 1 2 3; do timeout "${T:-110}" godot --headless --path . -- test=model_tool look=$2 part=$k/4 ${3:+only=$3} 2>&1 | quiet & done; wait ;;
icons) timeout "${T:-170}" xvfb-run -a -s "-screen 0 640x360x24" godot --path . --windowed --resolution 640x360 --audio-driver Dummy --disable-vsync -- test=icon_tool look=$2 2>&1 | quiet ;;
*) sed -n 2,9p "$0" ;;
esac
