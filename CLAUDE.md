# Dustline: read this first
Private RTS game for one person's own use. Godot 4.8, GDScript. **Read `docs/HANDOVER.md` before doing anything**: what the
player wants, what is done, rules, commands, traps, next tasks. Reference about the original game: `docs/ZERO-HOUR.md`.

- After cloning: `tools/setup.sh` (builds the models, not kept in git). Then `tools/cloud.sh check` and `tools/cloud.sh test`.
- On Windows, in Git Bash: first `export PATH="$PWD/tools/win:$PATH"` (HANDOVER, "On a Windows computer").
- Work on branch `master` only: `git pull --rebase origin master` before you start and before you push. Never force-push.
- Release: `tools/release.sh OUT v6`, then `tools/wine_check.sh OUT/Dustline.exe`. Never send an app that was not started this way.
- `if X: a; b` on one line puts everything after the colon inside the `if`. `else` binds to the innermost `if`.
- Most files have CRLF line ends: keep them.
- Never put keys, names, e-mail addresses or files from other games into this repository. Only exception: the maps EA published under the GPL (`maps/zh_*`).
- Talk to the player in short, plain English. Say honestly what was not tested.
- Keep `docs/HANDOVER.md` true when something changes.
