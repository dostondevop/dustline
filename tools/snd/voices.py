"""Makes the robotic test voices from the lines in scripts/radio.gd. Needs espeak-ng and numpy.
Run from the project folder: python3 tools/snd/voices.py [--force]
A file that is already there is kept, so real recordings are not overwritten; --force replaces all of them."""
import io, os, re, subprocess, sys, wave
import numpy as np
RATE = 22050
VOICE = {"en": "en-us", "ru": "ru", "uz": "uz"}
WHO = {"base": ("m2", 44, 172), "town": ("m2", 44, 165),
       "built": ("m2", 44, 165), "win": ("m2", 42, 158), "lose": ("m2", 38, 150), "hit": ("m3", 56, 190),
       "rifle": ("m3", 48, 182), "rpg": ("m7", 40, 172), "droneop": ("m4", 66, 182), "digger": ("m6", 28, 150), "truck": ("m5", 52, 175), "gun": ("m1", 58, 195),
       "tank": ("m7", 28, 158), "arty": ("m2", 36, 160), "aa": ("m4", 46, 172), "heli": ("m1", 40, 160), "jet": ("m3", 60, 200), "sea": ("m6", 40, 155)}   # speaker, pitch, words a minute

def speak(text, lang, who):
    out = subprocess.run(["espeak-ng", "-v", f"{VOICE[lang]}+{who[0]}", "-p", str(who[1]), "-s", str(who[2]), "--stdout", text], check=True, capture_output=True).stdout
    i = out.index(b"data") + 8                       # a wav written to a pipe has no true length in its header
    assert int.from_bytes(out[24:28], "little") == RATE
    x = np.frombuffer(out[i:len(out) - (len(out) - i) % 2], "<i2").astype(float) / 32768
    loud = np.nonzero(np.abs(x) > 0.01)[0]; x = x[max(loud[0] - 400, 0):loud[-1] + 1200]
    x = np.tanh(x * 0.16 / np.sqrt(np.mean(x ** 2)) * 1.0); x *= 0.9 / max(np.abs(x).max(), 0.9)      # same loudness for all
    f = np.linspace(0, 1, 200); x[:200] *= f; x[-200:] *= f[::-1]
    return x

src = open("scripts/radio.gd", encoding="utf8").read(); block = src[src.index("const SAY"):src.index("const GAP")]
made = kept = 0
for name, lines in re.findall(r'"(\w+)": \[(.+)\],', block):
    for i, line in enumerate(re.findall(r'"([^"]+)"', lines), 1):
        for lang, text in zip(("en", "ru", "uz"), line.split("|")):
            p = f"audio/voice/{lang}/{name}{i}.wav"; os.makedirs(os.path.dirname(p), exist_ok=True)
            if os.path.exists(p) and "--force" not in sys.argv: kept += 1; continue
            x = speak(text, lang, WHO.get(name) or WHO.get(name.split("_")[-1], (("m3", 44, 175), ("m7", 48, 178), ("m1", 40, 170))[(i - 1) % 3]))
            with wave.open(p, "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes((x * 32767).astype("<i2").tobytes())
            made += 1; print(f"{p} {len(x) / RATE:.2f} s rms {np.sqrt(np.mean(x ** 2)):.3f}")
print("made", made, "kept", kept)
