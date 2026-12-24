"""Makes the radio voices with Google's Gemini speech service, one request for a character and a language.
Run from the project folder: python3 tools/snd/gemini_voices.py tank en,ru,uz [--put]
The key is never kept here: in the cloud the network adds it, elsewhere set GEMINI_API_KEY.
Raw recordings go to build/voices (kept, so nothing is asked twice). --put cuts them and writes audio/voice."""
import base64, difflib, io, json, os, re, sys, time, urllib.error, urllib.request, wave
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
URL = "https://generativelanguage.googleapis.com/v1beta/interactions"; RAW = os.environ.get("VOICE_RAW", "build/voices")
MODELS = ["gemini-3.8-flash-tts", "gemini-3.8-flash-lite-tts"]        # the free allowance is counted for each model
VOICE = {"rifle": "Orus", "rpg": "Sadachbia", "droneop": "Leda", "digger": "Algenib", "truck": "Achird", "gun": "Fenrir", "tank": "Charon", "arty": "Rasalgethi",
         "aa": "Kore", "heli": "Algieba", "jet": "Erinome", "sea": "Alnilam", "hq": "Despina", "field": "Puck"}
LANG = {"en": ("English", 0), "ru": ("Russian", 1), "uz": ("Uzbek", 2)}
EARS = ["gemini-3.5-flash", "gemini-2.5-flash", "gemini-3.6-flash", "gemini-3.8-flash", "gemini-3.5-flash-lite"]
RATE = 22050

def sheet():
    page = open("docs/VOICE-SHEET.html", encoding="utf8").read(); dec = json.JSONDecoder()
    notes = dec.raw_decode(page, page.index("const N=") + 8)[0]; text = dec.raw_decode(page, page.index("const T=") + 8)[0]; files = {}
    for sec in re.findall(r'<section id="(\w+)">(.*?)</section>', page, re.S): files[sec[0]] = (re.findall(r"<tr><td><code>(\w+)</code>", sec[1]), re.findall(r"<dd>(.*?)</dd>", sec[1]))
    return notes, text, files

def ask(who, lang):
    """The whole script of one character in one request; every sentence carries its own direction."""
    notes, text, files = sheet(); name, l = LANG[lang]; age, char, _ = files[who][1]; lines = text[who][l][1].split("\n"); items = []
    for i, (line, n) in enumerate(zip(lines, notes[who])):
        style = f"{name} military radio. {age}, {char.lower()}. {n[0]}; {n[1].lower()}. {n[2]}"
        items.append({"type": "text", "text": line + (" <long pause>" if i < len(lines) - 1 else ""), "annotations": [{"type": "speech_metadata", "style": style}]})
    for model in MODELS:
        for i, t in enumerate(items): t["text"] = lines[i] + (" <long pause>" if i < len(lines) - 1 and "lite" not in model else "")      # the small model reads the mark aloud
        body = {"model": model, "input": [{"type": "user_input", "content": items}], "response_format": {"type": "audio"}, "generation_config": {"speech_config": [{"voice": VOICE[who]}]}}
        head = {"Content-Type": "application/json", "x-goog-api-key": os.environ.get("GEMINI_API_KEY", "added-by-the-network")}
        for _ in range(5):
            try:
                with urllib.request.urlopen(urllib.request.Request(URL, json.dumps(body).encode(), head), timeout=280) as r: return find(json.load(r)), model
            except urllib.error.HTTPError as e:
                msg = e.read().decode(errors="replace"); wait = re.search(r"retry in (?:(\d+)h)?(?:(\d+)m)?([\d.]+)s", msg)
                if e.code == 503: time.sleep(20); continue              # busy, not refused
                if e.code != 429: raise SystemExit(f"{who} {lang}: error {e.code}: {msg[:600]}")
                sec = sum(float(x or 0) * k for x, k in zip(wait.groups(), (3600, 60, 1))) if wait else 9e9
                if sec > 65: print(model, "has no free requests left today"); break
                time.sleep(sec + 1)
    raise SystemExit(f"{who} {lang}: no free requests left today, or the service is busy")

def find(o):
    if isinstance(o, dict):
        if o.get("type") == "audio" and o.get("data"): return base64.b64decode(o["data"])
        o = list(o.values())
    if isinstance(o, list):
        for x in o:
            a = find(x)
            if a: return a

def load(p):
    with wave.open(p) as w: assert w.getsampwidth() == 2; x = np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(float).reshape(-1, w.getnchannels()).mean(1) / 32768; return x, w.getframerate()

def pieces(x, rate):
    """The recording parted at every pause: (start, end) in hundredths of a second."""
    h = rate // 100; e = np.sqrt(np.mean(x[:len(x) // h * h].reshape(-1, h) ** 2, 1)); loud = np.nonzero(e > max(e.max() * 0.03, 0.002))[0]; out = [[loud[0], loud[0]]]
    for i in loud:
        if i - out[-1][1] > 18: out.append([i, i])
        out[-1][1] = i
    out = [(int(p), int(q)) for p, q in out if q - p > 6]; power = [np.sqrt(np.mean(e[p:q] ** 2)) for p, q in out]; mid = np.median([v for v, (p, q) in zip(power, out) if q - p > 40])
    alone = lambda i: (i == 0 or out[i][0] - out[i - 1][1] > 30) and (i == len(out) - 1 or out[i + 1][0] - out[i][1] > 30)
    return [o for i, o in enumerate(out) if not (o[1] - o[0] < 26 and alone(i) and power[i] < mid * 0.5)]      # short quiet sounds on their own are breaths

def ask_ears(sound, lang):
    parts = [{"inline_data": {"mime_type": "audio/wav", "data": base64.b64encode(sound).decode()}}, {"text": f"Write down every {LANG[lang][0]} word that is spoken in this recording, one sentence on each line" + (", in Latin letters" if lang == "uz" else "") + ". Write numbers as words. Nothing else."}]
    body = json.dumps({"contents": [{"parts": parts}], "generationConfig": {"temperature": 0}}).encode(); err = ""
    for model in EARS:
        try:
            q = urllib.request.Request(URL.replace("interactions", f"models/{model}:generateContent"), body, {"Content-Type": "application/json", "x-goog-api-key": os.environ.get("GEMINI_API_KEY", "added-by-the-network")})
            with urllib.request.urlopen(q, timeout=60) as f: return "".join(t.get("text", "") for t in json.load(f)["candidates"][0]["content"]["parts"])
        except urllib.error.HTTPError as e: err = f"{model} {e.code} {e.read().decode(errors='replace')[:200]}"
        except (TimeoutError, urllib.error.URLError, KeyError, ValueError) as e: err = f"{model} {e!r}"
    raise ValueError("nobody could listen: " + err)

def listen(who, lang):
    """A listening model writes down the whole recording. It is not told what should be said, so this checks the words."""
    p = f"{RAW}/{who}_{lang}.txt"
    if not os.path.exists(p): t = ask_ears(open(f"{RAW}/{who}_{lang}.wav", "rb").read(), lang); open(p, "w", encoding="utf8").write(t)
    return open(p, encoding="utf8").read()

def same(a, b):
    f = lambda t: re.sub(r"[\W_]", "", re.sub("[\u2018\u2019\u02bb\u02bc'`]", "", t.lower().replace("\u0451", "\u0435")))
    return difflib.SequenceMatcher(None, f(a), f(b), False).ratio()

def match(lines, at):
    """Joins the pieces to sentences: long pauses part sentences, and every sentence should last as long as its letters need."""
    n, m = len(lines), len(at); size = [len(re.sub(r"\W", "", t)) + 5 for t in lines]; dur = [(b - a) / 100 for a, b in at]; k = sum(dur) / sum(size); best = {(0, 0): (0.0, None)}
    if m < n: raise ValueError(f"only {m} pieces for {n} sentences")
    for i in range(1, n + 1):
        for j in range(i, m - (n - i) + 1):
            gap = min((at[j][0] - at[j - 1][1]) / 100, 1.5) if j < m else 0
            c = [(best[(i - 1, q)][0] + gap * 1.5 - np.log(sum(dur[q:j]) / (k * size[i - 1])) ** 2 * 1.5, q) for q in range(i - 1, j) if (i - 1, q) in best]
            if c: best[(i, j)] = max(c)
    out = []; j = m
    for i in range(n, 0, -1): q = best[(i, j)][1]; out.append((q, j)); j = q
    out = out[::-1]; inside = [(at[q + 1][0] - at[q][1]) / 100 for i, j in out for q in range(i, j - 1)]; between = [(at[j][0] - at[j - 1][1]) / 100 for _, j in out[:-1]]
    odd = [round(sum(dur[i:j]) / (k * z), 2) for (i, j), z in zip(out, size)]
    return out, min(between), max(inside, default=0), odd

def finish(x, rate):
    n = int(len(x) * RATE / rate); f = np.fft.rfft(x); k = n // 2 + 1; y = np.fft.irfft(f[:k] if len(f) >= k else np.pad(f, (0, k - len(f))), n) * n / len(x)
    y = np.tanh(y * 0.16 / np.sqrt(np.mean(y ** 2))); y *= 0.9 / max(np.abs(y).max(), 0.9); r = np.linspace(0, 1, 200); y[:200] *= r; y[-200:] *= r[::-1]; return y

def put(who, lang):
    names = sheet()[2][who][0]; text = sheet()[1][who][LANG[lang][1]][1]; lines = text.split("\n"); x, rate = load(f"{RAW}/{who}_{lang}.wav"); at = pieces(x, rate); cuts, between, inside, odd = match(lines, at); h = rate // 100
    heard = listen(who, lang); fit = same(text, heard); print(f"{who} {lang}: words {fit:.2f}, shortest pause between sentences {between:.2f} s, longest inside {inside:.2f} s, lengths {odd}")
    aloud = re.search("pause|пауз|pauza", heard.lower())
    if aloud or fit < 0.93 or max(odd) > 2.2 or min(odd) < 0.45 or between < 0.3: print("   NOT PUT. heard:", heard.replace("\n", " / ")); return
    for n, (i, j) in zip(names, cuts):
        y = finish(x[max(at[i][0] - 4, 0) * h:(at[j - 1][1] + 10) * h], rate)
        with wave.open(f"audio/voice/{lang}/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes((y * 32767).astype("<i2").tobytes())

if __name__ == "__main__":
    os.makedirs(RAW, exist_ok=True)
    for who in sys.argv[1].split(","):
        for lang in sys.argv[2].split(","):
            p = f"{RAW}/{who}_{lang}.wav"
            if not os.path.exists(p):
                data, model = ask(who, lang)
                if not data: raise SystemExit(f"{who} {lang}: the answer holds no sound")
                open(p, "wb").write(data); print(who, lang, "made with", model, VOICE[who])
            if "--put" in sys.argv: put(who, lang)
