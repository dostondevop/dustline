#!/bin/bash
# Once after cloning (Linux, godot 4.8 on the path): builds the model files that are not kept in git, then the button pictures.
# Needs xvfb. Repeat safely: it only takes time. For one look: tools/setup.sh green_summer
cd "$(dirname "$0")/.." || exit 1
command -v xvfb-run >/dev/null || { echo "xvfb-run is missing: apt-get install -y xvfb"; exit 1; }
godot --headless --path . --import >/dev/null 2>&1
for l in ${1:-green_summer desert_summer green_winter}; do
	T=900 tools/cloud.sh models "$l"; T=600 tools/cloud.sh icons "$l"
done
godot --headless --path . --import >/dev/null 2>&1
for d in green desert winter; do echo "models/$d: $(ls models/$d 2>/dev/null | wc -l) files"; done
