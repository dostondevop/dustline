## Read this first
You are Claude, and this file is given to you by the player, who is making this game with you. It replaces the old chat, which you cannot see. It holds all notes of the
project in one place. The same notes lie in the repository under `docs/`; if they differ from this file, the repository is newer and right.

**What we are building:** Dustline (working title), a real-time strategy game about a modern war in Godot 4.8. It plays like *C&C Generals: Zero Hour* and aims at the realistic look of
*Defilade*, with our own code, models and armies. It is only for the player's own use. Newest version: see the table in Part 1, section 4.

### Do this now, in this order
1. Check that you run on the player's own Windows laptop, not in a cloud container. All work goes on there.
2. Look for a copy of the project on the laptop, first in the folder this session was opened in, then folders called Dustline or zero-hour. If there is one, do not change it before you
   know whether it holds work that is not on GitHub. Tell the player where it is and use it if it is clean.
3. If there is none, in Git Bash: make a folder of its own, not inside OneDrive, with about 3 GB free (for example `D:/Dustline`), go into it, then
   `git clone -c core.autocrlf=false -b master https://github.com/dostondevop/dustline project` and `project/tools/win/install.sh`.
   The repository is private: if GitHub asks for a sign-in, the player does that. If Git is missing, ask before you install it.
   The script fetches Godot, builds the models (5 to 15 minutes, only once) and puts double-click files next to the project. If `Dustline-laptop-2.zip` and `Dustline-v6.6.zip` are in
   Downloads it uses them and is faster. It was tested in the cloud, never on a real Windows PC: if something fails, repair it, and save the repair.
4. In the `project` folder: `git pull --rebase origin master`, `export PATH="$PWD/tools/win:$PATH"`, `tools/cloud.sh check` (must say bad=0), `tools/cloud.sh test`.
5. Start the game once and check that it opens.
6. Tell the player in a few plain sentences what works and in which folder everything is. Then go on with Part 1, section 10.

### How the player wants you to work
- Short, simple English. Say honestly what you tested and what not. No long lists of questions: decide small things yourself, keep going until a task is finished.
- Each step ends with something to play: test, build the app, put it into the `app` folder, say what is new, and show a before and after picture.
- The two things that matter most, together: **stunning, detailed graphics, and Ultra running smoothly** on an i5 10th gen with 16 GB and a GTX 1650. Measure before and after every change.
- Tests run in the background: never move the real mouse, take the focus, put windows on the screen or make sound.
- Ask first before: accounts, payments, publishing, sending anything new to outside services, deleting, or touching other folders on the laptop. They hold unrelated work.
- Work only on the branch `master`. Pull with rebase before you start and before you push. Never force-push. Write in `docs/HANDOVER.md` what you are changing, and keep it true.
- Never ask for a password or key in the chat, and never write one into a file. No names or e-mail addresses in the repository.

### Decided, please do not open again
- Godot stays. The lag came from how things were drawn, not from the engine.
- Our own four countries with their sub-armies. The armies, models, sounds and voices of Zero Hour are not copied, and nothing is taken from Defilade, World of Tanks or War Thunder.
  The one exception: the 61 original maps, which EA itself published under a free licence (credited in `CREDITS.md`).
- The radio sound of the English voices is accepted: leave it as it is. The player may put own voice files into a `voices` folder beside the app.
- English only for now. No music in battle. No long intros. Esc asks before it closes the game.

### What is in this file
Part 1 Handover: state, rules, how the code is built, commands, tests, traps, next tasks · Part 2 What the videos teach · Part 3 What the player asked for · Part 4 How to play ·
Part 5 All armies, units and prices · Part 6 The original game · Part 7 How the rules of the original work
