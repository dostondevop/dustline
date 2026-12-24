"""Makes the radio voices with Google's Gemini speech service, one request for a character and a language.
Run from the project folder: python3 tools/snd/gemini_voices.py tank en,ru,uz [--put]
The key is never kept here: in the cloud the network adds it, elsewhere set GEMINI_API_KEY.
Raw recordings go to build/voices (kept, so nothing is asked twice). --put cuts them and writes audio/voice."""
import base64, json, os, re, sys, time, urllib.error, urllib.request, wave
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
URL = "https://generativelanguage.googleapis.com/v1beta/interactions"; RAW = os.environ.get("VOICE_RAW", "build/voices")
MODELS = ["gemini-3.8-flash-tts", "gemini-3.8-flash-lite-tts"]        # the free allowance is counted for each model
VOICE = {"rifle": "Orus", "rpg": "Sadachbia", "droneop": "Leda", "digger": "Algenib", "truck": "Achird", "gun": "Fenrir", "tank": "Charon", "arty": "Rasalgethi",
         "aa": "Kore", "heli": "Algieba", "jet": "Erinome", "sea": "Alnilam", "hq": "Despina", "field": "Puck"}
LANG = {"en": ("English", 0), "ru": ("Russian", 1), "uz": ("Uzbek", 2)}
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
        body = {"model": model, "input": [{"type": "user_input", "content": items}], "response_format": {"type": "audio"}, "generation_config": {"speech_config": [{"voice": VOICE[who]}]}}
        head = {"Content-Type": "application/json", "x-goog-api-key": os.environ.get("GEMINI_API_KEY", "added-by-the-network")}
        for _ in range(3):
            try:
                with urllib.request.urlopen(urllib.request.Request(URL, json.dumps(body).encode(), head), timeout=280) as r: return find(json.load(r)), model
            except urllib.error.HTTPError as e:
                msg = e.read().decode(errors="replace"); wait = re.search(r"retry in (?:(\d+)h)?(?:(\d+)m)?([\d.]+)s", msg)
                if e.code != 429: raise SystemExit(f"{who} {lang}: error {e.code}: {msg[:600]}")
                sec = sum(float(x or 0) * k for x, k in zip(wait.groups(), (3600, 60, 1))) if wait else 9e9
                if sec > 65: print(model, "has no free requests left today"); break
                time.sleep(sec + 1)
    raise SystemExit("no free requests left today")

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

def cut(x, rate, n):
    """n sentences: the n-1 longest silences part them. Refuses when a pause inside a sentence is nearly as long."""
    h = rate // 100; e = np.sqrt(np.mean(x[:len(x) // h * h].reshape(-1, h) ** 2, 1)); loud = np.nonzero(e > max(e.max() * 0.03, 0.002))[0]
    gaps = sorted(((b - a, a, b) for a, b in zip(loud, loud[1:]) if b - a > 12), reverse=True)
    if len(gaps) < n - 1: raise ValueError(f"only {len(gaps) + 1} parts for {n} sentences")
    if len(gaps) >= n and n > 1 and gaps[n - 1][0] > gaps[n - 2][0] * 0.75: raise ValueError(f"unclear pauses: {[g[0] / 100 for g in gaps[:n + 2]]} s")
    at = sorted(gaps[:n - 1], key=lambda g: g[1]); a = [loud[0]] + [g[2] for g in at]; b = [g[1] for g in at] + [loud[-1]]
    return [x[max(s - 4, 0) * h:(t + 10) * h] for s, t in zip(a, b)]

def finish(x, rate):
    n = int(len(x) * RATE / rate); f = np.fft.rfft(x); k = n // 2 + 1; y = np.fft.irfft(f[:k] if len(f) >= k else np.pad(f, (0, k - len(f))), n) * n / len(x)
    y = np.tanh(y * 0.16 / np.sqrt(np.mean(y ** 2))); y *= 0.9 / max(np.abs(y).max(), 0.9); r = np.linspace(0, 1, 200); y[:200] *= r; y[-200:] *= r[::-1]; return y

def put(who, lang):
    names = sheet()[2][who][0]; x, rate = load(f"{RAW}/{who}_{lang}.wav"); parts = cut(x, rate, len(names))
    for n, p in zip(names, parts):
        y = finish(p, rate)
        with wave.open(f"audio/voice/{lang}/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes((y * 32767).astype("<i2").tobytes())
    print(who, lang, "put", len(parts), "seconds", [round(len(p) / rate, 1) for p in parts])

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
