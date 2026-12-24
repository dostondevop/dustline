"""Makes docs/VOICE-SHEET.html from the lines in scripts/radio.gd: who speaks, how, and texts to copy into a voice tool.
Run from the project folder: python3 tools/snd/voice_sheet.py"""
import html, json, re
# id, title, gender, age and voice type, character, how to say it, message names
CAST = [
 ("rifle", "Rifle team leader", "Male", "30, medium-low, slightly rough", "Steady, dry humour, looks after the squad", "Short and firm. Attack lines are shouted."),
 ("rpg", "Rocket soldier", "Male", "35, low and heavy", "Strong, cheerful, carries too much", "Relaxed, a little out of breath. Attack lines loud and quick."),
 ("droneop", "Drone operator", "Female", "22, light and quick", "Clever, nervous, hates noise", "Unsure and fast, almost whispering. Excited when attacking."),
 ("digger", "Digger driver", "Male", "55, low, gravelly", "Grumpy, tired, does the job anyway", "Slow, with a sigh. Never shouts."),
 ("truck", "Supply truck driver", "Male", "40, medium, warm", "Friendly, chatty, knows every road", "Easy and smiling."),
 ("gun", "Gun truck driver", "Male", "25, medium-high, bright", "Reckless, loves speed", "Fast, loud, grinning, over an engine."),
 ("tank", "Tank commander", "Male", "45, very deep", "Proud, calm, sure of the crew", "Slow and heavy. Attack lines are strong commands."),
 ("arty", "Howitzer officer", "Male", "50, low, precise", "Polite, exact, dark humour", "Calm and clear, like reading numbers."),
 ("aa", "Air defence operator", "Female", "30, medium, cool", "Watchful, confident, few words", "Flat and focused. Sharper when launching."),
 ("heli", "Helicopter pilot", "Male", "40, low, smooth", "Nothing surprises this pilot", "Very relaxed, quiet, slow, even in battle."),
 ("jet", "Jet pilot", "Female", "28, medium, crisp", "Sharp, impatient, a bit arrogant", "Fast and clipped. No feeling wasted."),
 ("sea", "Ship captain", "Male", "60, deep, weathered", "Old sailor, commands respect", "Slow and carrying, as if over wind."),
 ("hq", "Headquarters officer", "Female", "35, medium, clear", "Professional, in control", "Clear news voice. Urgent for the base, proud for victory, heavy for defeat."),
 ("field", "Soldier in the field", "Male", "25, medium", "Ordinary soldier under pressure", "Quick. The help calls are frightened shouts."),
]
GROUP = {"hq": ["base", "town", "built", "win", "lose"], "field": ["hit", "fell", "enter", "build", "fly"]}
MOOD = {"pick": "ready", "move": "going", "attack": "attacking, more energy", "base": "alarm", "town": "proud", "built": "neutral", "win": "proud, warm", "lose": "serious, slow", "hit": "shouting, afraid", "fell": "bad news", "enter": "quick, low", "build": "matter of fact", "fly": "focused"}
LANG = ["English", "Russian", "Uzbek"]
src = open("scripts/radio.gd", encoding="utf8").read(); block = src[src.index("const SAY"):src.index("const WHO")]
say = {n: [t.split("|") for t in re.findall(r'"([^"]+)"', b)] for n, b in re.findall(r'"(\w+)": \[(.+)\],', block)}
NOTE = dict((l.split("|")[0], l.strip().split("|")[1:]) for l in open("tools/snd/directions.txt", encoding="utf8") if l.strip())      # feeling, speed and loudness, how to say it
used = set(); out = []; total = 0
for cid, title, sex, voice, char, how in CAST:
    names = GROUP.get(cid) or [k + "_" + cid for k in ("pick", "move", "attack") if k + "_" + cid in say]
    rows = [(f"{n}{i}", MOOD[n.split("_")[0]], t) for n in names for i, t in enumerate(say[n], 1)]; used |= set(names); total += len(rows)
    todo = " ".join(f"Line {k}: {NOTE[n][0].lower()}; {NOTE[n][1].lower()}. {NOTE[n][2]}" for k, (n, _, _) in enumerate(rows, 1))
    copy = []
    for l in range(3):
        style = f"Speak in {LANG[l]}. Voice: {sex.lower()}, {voice}. Character: {char.lower()}. Delivery: {how} Military radio message, no music, no effects, clean recording. Leave two seconds of silence between the lines. {todo} (Quoted words are from the English text; stress the same idea in the language spoken.) Do not read these directions aloud. Say only the lines given."
        copy.append((style, "\n".join(t[l] for _, _, t in rows)))
    out.append(dict(id=cid, title=title, sex=sex, voice=voice, char=char, how=how, rows=rows, notes=[NOTE[n] for n, _, _ in rows], copy=copy))
assert used == set(say), set(say) - used
assert set(NOTE) == {f"{n}{i}" for n in say for i in range(1, len(say[n]) + 1)}
e = html.escape
def card(c):
    btn = "".join(f'<div class="lang"><b>{LANG[l]}</b><button data-c="{c["id"]}" data-l="{l}" data-k="0">Copy voice description</button><button data-c="{c["id"]}" data-l="{l}" data-k="1">Copy lines</button><span>save as <code>{c["id"]}_{("en","ru","uz")[l]}</code></span></div>' for l in range(3))
    rows = "".join(f'<tr><td><code>{n}</code><br><small>{e(NOTE[n][0])}. {e(NOTE[n][1])}.<br>{e(NOTE[n][2])}</small></td>' + "".join(f"<td>{e(x)}</td>" for x in t) + "</tr>" for n, m, t in c["rows"])
    return f'''<section id="{c["id"]}"><h2>{e(c["title"])} <em>{c["sex"]}</em></h2><dl><dt>Voice</dt><dd>{e(c["voice"])}</dd><dt>Character</dt><dd>{e(c["char"])}</dd><dt>How to say it</dt><dd>{e(c["how"])}</dd></dl>{btn}<div class="wide"><table><tr><th>File and how to say it</th><th>English</th><th>Russian</th><th>Uzbek</th></tr>{rows}</table></div></section>'''
page = f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Dustline voice sheet</title><style>
:root{{color-scheme:light dark;--b:light-dark(#fff,#1b1d1a);--p:light-dark(#f3f2ec,#252822);--i:light-dark(#22241f,#e9e8df);--m:light-dark(#62655a,#a5a898);--a:light-dark(#4d5f22,#b9cf7c);--l:light-dark(#d8d7cc,#3b3f35)}}
body{{margin:0 auto;max-width:960px;padding:20px 16px 60px;background:var(--b);color:var(--i);font:16px/1.5 system-ui,sans-serif}}h1{{margin:0 0 4px}}h2{{margin:0 0 8px;font-size:21px}}h2 em{{font-style:normal;font-size:14px;color:var(--a);margin-left:6px}}
section{{background:var(--p);border-radius:8px;padding:16px;margin:18px 0}}dl{{display:grid;grid-template-columns:auto 1fr;gap:2px 14px;margin:0 0 12px}}dt{{color:var(--m)}}dd{{margin:0}}
.lang{{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:6px 0}}.lang b{{width:64px}}.lang span,small{{color:var(--m);font-size:14px}}button{{font:inherit;font-size:15px;min-height:40px;padding:4px 12px;border:1px solid var(--l);border-radius:6px;background:var(--b);color:var(--i);cursor:pointer}}button.ok{{border-color:var(--a);color:var(--a)}}
.wide{{overflow-x:auto;margin-top:12px}}table{{border-collapse:collapse;width:100%;min-width:720px}}td:first-child{{width:34%}}td,th{{text-align:left;vertical-align:top;padding:7px 10px 7px 0;border-top:1px solid var(--l)}}code{{font-size:14px}}nav a{{color:var(--a);display:inline-block;margin:4px 12px 4px 0}}</style></head><body>
<h1>Dustline voice sheet</h1><p>{len(CAST)} characters, {total} lines in each language.</p>
<ol><li>Pick a character and a language.</li><li>Copy the voice description into the tool's style box. If it has none, choose a voice that fits the description.</li><li>Copy the lines, make the sound and listen to it.</li><li>Save it under the name shown. One long file with a pause between lines is fine; it can be cut up later.</li></ol>
<p>Use the same voice for a character every time. Do not add a radio effect or music, because the game adds the radio sound. Do not copy the voice of a real person or of another game.</p>
<nav>{"".join(f'<a href="#{c["id"]}">{e(c["title"])}</a>' for c in out)}</nav>{"".join(card(c) for c in out)}
<script>const N={json.dumps({c["id"]: c["notes"] for c in out}, ensure_ascii=False)};const T={json.dumps({c["id"]: c["copy"] for c in out}, ensure_ascii=False).replace("</", "<\\/")};
document.querySelectorAll("button").forEach(b=>b.onclick=async()=>{{const t=T[b.dataset.c][b.dataset.l][b.dataset.k];let ok=true;try{{await navigator.clipboard.writeText(t)}}catch(_){{const a=document.createElement("textarea");a.value=t;document.body.append(a);a.select();ok=document.execCommand("copy");a.remove()}}const o=b.textContent;b.textContent=ok?"Copied":"Copy failed";b.classList.toggle("ok",ok);setTimeout(()=>{{b.textContent=o;b.classList.remove("ok")}},1200)}});</script></body></html>'''
open("docs/VOICE-SHEET.html", "w", encoding="utf8", newline="\n").write(page); print("characters", len(CAST), "lines", total, "letters", [sum(len(c["copy"][l][1]) for c in out) for l in range(3)])
