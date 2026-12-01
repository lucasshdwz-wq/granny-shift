# Makes every sound and the music for Granny Shift. No samples, all synthesized.
import numpy as np, wave, os, sys
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), '..', 'sounds')
rng = np.random.default_rng(3)

def save(name, x, vol=0.9):
    x = np.asarray(x, dtype=np.float64)
    peak = np.max(np.abs(x)) or 1
    x = x / peak * vol
    d = (np.clip(x, -1, 1) * 32767).astype('<i2')
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())

def t(d): return np.arange(int(SR * d)) / SR
def env(n, a=0.005, r=None, curve=4.0):
    e = np.ones(n); na = max(1, int(a * SR)); e[:na] = np.linspace(0, 1, na)
    tail = np.linspace(1, 0, n - na) ** curve if r is None else None
    if tail is not None: e[na:] = tail
    return e
def lp(x, a):  # one-pole low-pass, a in 0..1 (smaller = darker)
    y = np.zeros_like(x); acc = 0.0
    for i in range(len(x)): acc += a * (x[i] - acc); y[i] = acc
    return y
def noise(d): return rng.uniform(-1, 1, int(SR * d))
def sine(f, d, ph=0): return np.sin(2 * np.pi * np.cumsum(np.full(int(SR * d), f) if np.isscalar(f) else f) / SR + ph)

# poof: soft airy burst with a little pitch drop
n = noise(0.45); x = lp(n, 0.25) * env(len(n), 0.01, curve=2.5)
x += 0.4 * sine(np.linspace(520, 180, len(n)), 0.45) * env(len(n), 0.002, curve=6)
save('poof', x, 0.8)

# unpoof: reverse-ish pop
n = noise(0.3); x = lp(n, 0.35) * np.linspace(0, 1, len(n)) ** 2 * env(len(n), 0.25, curve=0.3)
x += 0.5 * sine(np.linspace(200, 640, len(n)), 0.3) * np.linspace(0, 1, len(n))
save('unpoof', x, 0.7)

# bonk: wooden knock with pitch drop
d = 0.35; f = np.linspace(330, 140, int(SR * d)); x = sine(f, d) * env(len(f), 0.001, curve=7)
x += 0.6 * lp(noise(d), 0.5) * env(len(f), 0.001, curve=20)
save('bonk', x)

# coin: two bright bell tones
x = np.zeros(int(SR * 0.6))
for i, fr in enumerate([1319, 1760]):
    s = int(i * 0.08 * SR); seg = t(0.6)[: len(x) - s]
    tone = (np.sin(2 * np.pi * fr * seg) + 0.3 * np.sin(2 * np.pi * fr * 2.01 * seg)) * np.exp(-seg * 7)
    x[s:] += tone
save('coin', x, 0.6)

# ruby: magical shimmer arpeggio
x = np.zeros(int(SR * 1.6))
for i, fr in enumerate([784, 988, 1175, 1568, 1976]):
    s = int(i * 0.09 * SR); seg = t(1.6)[: len(x) - s]
    x[s:] += (np.sin(2 * np.pi * fr * seg) + 0.25 * np.sin(2 * np.pi * fr * 3 * seg)) * np.exp(-seg * 3)
save('ruby', x, 0.6)

# step: tiny soft tap
n = noise(0.07); x = lp(n, 0.15) * env(len(n), 0.002, curve=5)
save('step', x, 0.5)

# ring: old alarm clock bell, 1.6 s
d = 1.6; tt = t(d); clap = (np.sin(2 * np.pi * 18 * tt) > 0).astype(float)
bell = np.sin(2 * np.pi * 2350 * tt) + 0.6 * np.sin(2 * np.pi * 3170 * tt) + 0.3 * np.sin(2 * np.pi * 4720 * tt)
x = bell * (0.35 + 0.65 * clap) * env(len(tt), 0.01, curve=0.6)
save('ring', x, 0.55)

# caught: sad trombone-ish descending sting
x = np.array([])
for fr, d in [(392, 0.22), (370, 0.22), (349, 0.22), (330, 0.7)]:
    tt = t(d); vib = 1 + 0.012 * np.sin(2 * np.pi * 5.5 * tt) * (tt > 0.3)
    ph = np.cumsum(fr * vib) / SR * 2 * np.pi
    s = np.sign(np.sin(ph)) * 0.25 + np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.3 * np.sin(3 * ph)
    x = np.concatenate([x, lp(s, 0.18) * env(len(tt), 0.02, curve=1.2 if d > 0.5 else 0.4)])
save('caught', x, 0.6)

# huh: short rising "?" whistle for when granny gets suspicious
d = 0.3; f = np.linspace(600, 1100, int(SR * d)); x = sine(f, d) * env(len(f), 0.02, curve=1.5)
save('huh', x, 0.4)

# door: warm chime when the exit opens
x = np.zeros(int(SR * 1.2))
for i, fr in enumerate([523, 659, 784]):
    s = int(i * 0.12 * SR); seg = t(1.2)[: len(x) - s]
    x[s:] += np.sin(2 * np.pi * fr * seg) * np.exp(-seg * 2.5)
save('door', x, 0.55)

# hover: very short tick
d = 0.04; x = sine(1800, d) * env(int(SR * d), 0.001, curve=4)
save('tick', x, 0.25)

# ---- music: sneaky walking bass + brushed hats + vibraphone, 96 bpm, loops ----
bpm = 96; beat = 60 / bpm; bars = 8; L = int(SR * beat * 4 * bars)
mus = np.zeros(L)
def put(sig, at):
    s = int(at * SR); e = min(L, s + len(sig)); mus[s:e] += sig[: e - s]
def bass(fr, d):
    tt = t(d); ph = 2 * np.pi * fr * tt
    return (np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.1 * np.sin(3 * ph)) * np.exp(-tt * 5) * env(len(tt), 0.004, curve=0.2)
def vib(fr, d):
    tt = t(d)
    return (np.sin(2 * np.pi * fr * tt) + 0.15 * np.sin(2 * np.pi * fr * 4 * tt) * np.exp(-tt * 8)) * np.exp(-tt * 2.2) * (1 + 0.25 * np.sin(2 * np.pi * 5 * tt))
def note(m): return 440 * 2 ** ((m - 69) / 12)
# A minor-ish sneaky line (midi), one note per beat
line = [45, 48, 50, 51, 52, 50, 48, 47,   45, 48, 50, 51, 52, 55, 53, 52,
        41, 45, 48, 49, 50, 48, 45, 44,   45, 47, 48, 50, 52, 51, 50, 47]
for i, m in enumerate(line):
    put(bass(note(m), beat * 0.95) * 0.55, i * beat)
for i in range(bars * 8):  # hats on eighths, swung
    at = i * beat / 2 + (beat * 0.08 if i % 2 else 0)
    h = lp(noise(0.06), 0.9) - lp(noise(0.06), 0.3)
    put(h * env(len(h), 0.001, curve=6) * (0.10 if i % 2 else 0.06), at)
for i in range(bars * 2):  # soft kick on 1 and 3
    tt = t(0.18); k = np.sin(2 * np.pi * np.cumsum(np.linspace(110, 45, len(tt))) / SR) * np.exp(-tt * 18)
    put(k * 0.35, i * beat * 2)
mel = [(0, 76, 1), (1.5, 74, .5), (2, 72, 1), (3, 71, 1), (6, 69, 2),
       (8, 76, 1), (9.5, 77, .5), (10, 79, 1), (11, 76, 1), (14, 75, 1), (15, 76, 1),
       (16, 72, 1), (17.5, 71, .5), (18, 69, 1), (19, 68, 1), (22, 64, 2),
       (24, 69, .5), (24.5, 71, .5), (25, 72, 1), (26, 74, 1), (27, 75, 1), (28, 76, 3)]
for b, m, d in mel:
    put(vib(note(m), beat * d + 0.8) * 0.22, b * beat)
# tail wrap so the loop is seamless-ish
save('music', mus, 0.7)
print('ok')
