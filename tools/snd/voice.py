"""Makes spoken lines as game sounds: 44.1 kHz, mono, 16-bit WAV. Runs offline on the CPU.
Run with the voices environment:
  D:/tools/voices/.venv/Scripts/python.exe tools/snd/voice.py "Tank ready." -o tmp/voice/tank_ready.wav --voice am_michael --radio
  ... voice.py --batch lines.json      [{"text": "...", "out": "a.wav", "voice": "denis", "speed": 1.1, "radio": true}, ...]
Russian: denis, dmitri (Piper). Every other name is an English Kokoro voice (am_*, af_*, bm_*, bf_*)."""
import argparse, json, os, subprocess, sys
import numpy as np

M = 'D:/tools/voices/models/'
RU = ('denis', 'dmitri')
RATE = 44100
loaded = {}


def speak(text, voice, speed):
    if voice in RU:
        from piper_tts import PiperVoice, SynthesisConfig
        if voice not in loaded: loaded[voice] = PiperVoice.load(M + 'ru_RU-%s-medium.onnx' % voice)
        parts = list(loaded[voice].synthesize(text, syn_config=SynthesisConfig(length_scale=1 / speed)))
        return np.concatenate([p.audio_float_array for p in parts]), parts[0].sample_rate
    if 'kokoro' not in loaded:
        from kokoro_onnx import Kokoro
        loaded['kokoro'] = Kokoro(M + 'kokoro-v1.0.onnx', M + 'voices-v1.0.bin')
    k = loaded['kokoro']
    if voice not in k.get_voices(): sys.exit('unknown voice %s. English: %s. Russian: %s' % (voice, ' '.join(v for v in k.get_voices() if v[0] in 'ab'), ' '.join(RU)))
    return k.create(text, voice=voice, speed=speed, lang='en-gb' if voice[0] == 'b' else 'en-us')


def finish(x, sr, out, radio, deep=0):
    """trim silence, optional radio sound, even loudness, game format"""
    x = np.asarray(x, np.float32)
    loud = np.flatnonzero(np.abs(x) > 0.02 * np.abs(x).max())
    x = x[max(0, loud[0] - int(.02 * sr)):loud[-1] + int(.08 * sr)]
    if radio:
        n = len(x) + int(.16 * sr); y = np.zeros(n, np.float32); y[int(.06 * sr):int(.06 * sr) + len(x)] = x / np.abs(x).max()
        x = y
        chain = 'highpass=f=220:p=2,lowpass=f=4200:p=2,equalizer=f=2200:t=q:w=1:g=4,acompressor=threshold=0.15:ratio=3:attack=5:release=90:makeup=1.5,'
    else: chain = 'acompressor=threshold=0.15:ratio=3:attack=5:release=90:makeup=1.5,'
    if deep:  # semitones down, same length
        k = 2 ** (-deep / 12); chain = 'asetrate=%d,aresample=%d,atempo=%.5f,bass=g=3:f=150,' % (sr * k, sr, 1 / k) + chain
    chain += 'loudnorm=I=-18:TP=-2:LRA=7'
    d = os.path.dirname(os.path.abspath(out)); os.makedirs(d, exist_ok=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(sr), '-ac', '1', '-i', 'pipe:0', '-af', chain,
                    '-ar', str(RATE), '-ac', '1', '-c:a', 'pcm_s16le', out], input=x.astype('<f4').tobytes(), check=True)
    print('%s  %.2f s' % (out, len(x) / sr))


if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('text', nargs='?'); a.add_argument('-o', '--out'); a.add_argument('--voice', default='am_michael')
    a.add_argument('--speed', type=float, default=1.0); a.add_argument('--radio', action='store_true'); a.add_argument('--deep', type=float, default=0, help='semitones lower, 1 to 4'); a.add_argument('--batch')
    a = a.parse_args()
    if a.batch: jobs = json.load(open(a.batch, encoding='utf-8'))
    elif a.text and a.out: jobs = [dict(text=a.text, out=a.out, voice=a.voice, speed=a.speed, radio=a.radio, deep=a.deep)]
    else: sys.exit('give a text and -o FILE, or --batch FILE')
    for j in jobs:
        x, sr = speak(j['text'], j.get('voice', a.voice), j.get('speed', a.speed)); finish(x, sr, j['out'], j.get('radio', a.radio), j.get('deep', a.deep))
