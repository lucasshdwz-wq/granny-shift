# Extra sounds for the big update (elevator, powers, cat, glass). All synthesized.
import numpy as np, sys, os
sys.argv = [sys.argv[0]]
exec(open(os.path.join(os.path.dirname(__file__), 'make_sounds.py')).read().split('# poof:')[0])

# ding: elevator arrival bell
x = np.zeros(int(SR * 1.4))
for i, fr in enumerate([1047, 784]):
    s = int(i * 0.28 * SR); seg = t(1.4)[: len(x) - s]
    x[s:] += (np.sin(2*np.pi*fr*seg) + 0.4*np.sin(2*np.pi*fr*2.76*seg)) * np.exp(-seg * 3)
save('ding', x, 0.55)

# tv: blaring static + cheesy jingle, 2 s
d = 2.0; tt = t(d)
st = lp(noise(d), 0.6) * 0.35
mel = np.zeros_like(tt)
for i, m in enumerate([72, 76, 79, 76, 72, 74, 77, 74]):
    s = int(i * 0.25 * SR); e = min(len(tt), s + int(0.24 * SR)); seg = tt[: e - s]
    fr = 440 * 2 ** ((m - 69) / 12)
    mel[s:e] += np.sign(np.sin(2*np.pi*fr*seg)) * 0.25 * np.exp(-seg * 4)
save('tv', st + mel, 0.6)

# spin: washing machine rumble with a thumping drum, 2 s
d = 2.0; tt = t(d)
rum = lp(noise(d), 0.05) * (0.6 + 0.4 * np.sin(2*np.pi*6*tt)) + 0.5*np.sin(2*np.pi*55*tt) * (np.sin(2*np.pi*3*tt) > 0.6)
save('spin', rum, 0.7)

# lullaby: music box, 4 s
x = np.zeros(int(SR * 4.2))
for i, m in enumerate([76, 74, 72, 74, 76, 76, 76, 74, 74, 74, 76, 79, 79]):
    s = int(i * 0.3 * SR); seg = t(1.2)[: max(0, min(len(x) - s, int(1.2 * SR)))]
    fr = 440 * 2 ** ((m - 69) / 12)
    x[s:s+len(seg)] += (np.sin(2*np.pi*fr*seg) + 0.3*np.sin(2*np.pi*fr*4*seg)) * np.exp(-seg * 4)
save('lullaby', x, 0.5)

# hiss: cat hiss
n = noise(0.6); x = n * env(len(n), 0.03, curve=1.5)
x = x - lp(x, 0.3)
save('hiss', x, 0.6)

# meow
d = 0.55; tt = t(d); f = 520 + 260 * np.sin(np.pi * tt / d) ** 1.5
ph = np.cumsum(f) / SR * 2 * np.pi
x = (np.sin(ph) + 0.5*np.sin(2*ph) + 0.25*np.sin(3*ph)) * env(len(tt), 0.04, curve=1.2)
save('meow', lp(x, 0.4), 0.6)

# smash: breaking glass
x = np.zeros(int(SR * 1.0))
x += (noise(1.0) - lp(noise(1.0), 0.4)) * np.exp(-t(1.0) * 7)
for i in range(14):
    s = int(rng.uniform(0, 0.5) * SR); fr = rng.uniform(2500, 6500); seg = t(0.3)[: len(x) - s]
    x[s:s+len(seg)] += 0.3 * np.sin(2*np.pi*fr*seg) * np.exp(-seg * 25)
save('smash', x, 0.7)

# click: light switch
d = 0.08; x = lp(noise(d), 0.7) * env(int(SR*d), 0.0005, curve=12) + 0.4*sine(900, d)*env(int(SR*d), 0.0005, curve=10)
save('click', x, 0.6)

# snore
d = 1.6; tt = t(d)
x = lp(noise(d), 0.08) * np.sin(np.pi * np.clip(tt / 1.1, 0, 1)) ** 2 + 0.3*np.sin(2*np.pi*90*tt) * np.sin(np.pi*np.clip(tt/1.1,0,1))**2
save('snore', x, 0.6)

# wobble: things rattling on a table
d = 0.5; tt = t(d)
x = np.zeros_like(tt)
for i in range(6):
    s = int(i * 0.07 * SR); seg = tt[: len(tt) - s]
    x[s:] += np.sin(2*np.pi*(1900 + i*150)*seg) * np.exp(-seg * 40)
save('wobble', x, 0.5)

# whoosh: slipper throw
d = 0.35; n = noise(d); x = lp(n, 0.2) * np.sin(np.pi * t(d) / d) ** 2
save('whoosh', x, 0.6)

# sparkle: golden denture
x = np.zeros(int(SR * 0.9))
for i, fr in enumerate([1568, 2093, 2637, 3136]):
    s = int(i * 0.06 * SR); seg = t(0.9)[: len(x) - s]
    x[s:] += np.sin(2*np.pi*fr*seg) * np.exp(-seg * 6)
save('sparkle', x, 0.5)
print("ok")
