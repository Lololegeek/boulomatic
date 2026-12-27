# Fabrique tous les bruitages de Boulomatic (synthèse pure, aucun son externe).
import numpy as np, subprocess, sys, os
from scipy.signal import butter, sosfilt
SR = 32000
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
rng = np.random.default_rng(7)
T = lambda d: np.arange(int(d * SR)) / SR
noise = lambda d: rng.uniform(-1, 1, int(d * SR))
env = lambda t, k: np.exp(-t * k)
def filt(x, lo=None, hi=None):
    if lo and hi: return sosfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), x)
    return sosfilt(butter(2, lo or hi, 'high' if lo else 'low', fs=SR, output='sos'), x)
def sweep(f0, f1, d, k=None):
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * (k or 6 / d)); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def tone(f, d, k=8, h=(1, .4, .2)):
    t = T(d); return sum(a * np.sin(2 * np.pi * f * (i + 1) * t) for i, a in enumerate(h)) * env(t, k)
def seq(parts):  # (début, son)
    n = max(int(s * SR) + len(x) for s, x in parts); y = np.zeros(n)
    for s, x in parts: i = int(s * SR); y[i:i + len(x)] += x
    return y
def loopify(x, f=.12):
    n = int(f * SR); w = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = y[:n] * w + x[-n:] * (1 - w); return y
def babble(v, f0, d=.13):
    t = T(d); f = f0 * (1 + .12 * np.sin(2 * np.pi * 7 * t)); ph = np.cumsum(f) / SR
    s = 2 * (ph % 1) - 1; s = np.sign(s) * .4 + s * .6
    return sum(filt(s, c * .85, c * 1.18) * a for c, a in v) * np.sin(np.pi * t / d) ** .6
V = {'a': [(750, 1), (1250, .7), (2600, .3)], 'e': [(450, 1), (2000, .6), (2700, .3)], 'i': [(300, 1), (2300, .6), (3000, .3)], 'o': [(450, 1), (850, .8), (2500, .2)], 'u': [(330, 1), (700, .7), (2300, .2)], 'y': [(330, 1), (1700, .6), (2400, .3)]}
t = T
S = {
 'toc': tone(320, .1, 45, (1, .5, .3)) + filt(noise(.1), None, 1500) * env(T(.1), 70) * .8,
 'metal': tone(880, .3, 16, (1, .7, .5, .4)) + tone(1370, .3, 22) * .5,
 'assiette': tone(1500, .3, 18, (1, .3, .5)) + tone(2210, .3, 25) * .4,
 'canette': tone(1050, .18, 26, (1, .8, .3)) + filt(noise(.18), 3000) * env(T(.18), 40) * .4,
 'papier': filt(noise(.16), 2200, 9000) * env(T(.16), 22) * (1 + .6 * np.sin(2 * np.pi * 55 * T(.16))),
 'flap': filt(noise(.12), None, 900) * env(T(.12), 35) * 2 + sweep(190, 90, .12) * env(T(.12), 30) * .6,
 'pneu': sweep(170, 75, .22) * env(T(.22), 16) + filt(noise(.22), None, 700) * env(T(.22), 25),
 'piece': tone(2650, .5, 9, (1, .4)) + tone(3980, .5, 12, (1,)) * .5,
 'coin': seq([(0, sweep(700, 1150, .09, 20) * np.sin(np.pi * T(.09) / .09)), (.1, sweep(1150, 620, .13, 20) * np.sin(np.pi * T(.13) / .13))]),
 'prise': sweep(420, 640, .06, 30) * np.sin(np.pi * T(.06) / .06),
 'plop': sweep(260, 900, .09, 25) * env(T(.09), 25),
 'clac': seq([(0, filt(noise(.03), 1500) * env(T(.03), 120)), (.035, tone(620, .08, 50) + filt(noise(.08), 1200) * env(T(.08), 80))]),
 'clic': seq([(0, tone(520, .04, 90) + filt(noise(.04), 2000) * env(T(.04), 130)), (.05, tone(780, .05, 90) * .6)]),
 'touche': filt(noise(.05), 900, 5000) * env(T(.05), 100) + tone(430, .05, 110) * .5,
 'levier': seq([(0, filt(noise(.05), 600, 3500) * env(T(.05), 60)), (.06, filt(noise(.05), 600, 3500) * env(T(.05), 60)), (.13, tone(210, .16, 26, (1, .8, .6, .4)))]),
 'ding': tone(1568, .9, 5, (1, .25, .3)) + tone(2350, .9, 7, (1,)) * .3,
 'super': seq([(i * .085, tone(f, .4, 8, (1, .5, .25))) for i, f in enumerate([784, 988, 1175, 1568])]),
 'bravo': seq([(a, tone(f, d, 4, (1, .6, .5, .3, .2))) for a, f, d in [(0, 523, .25), (.16, 523, .25), (.32, 523, .25), (.48, 784, .9), (.48, 659, .9), (.48, 523, .9), (.95, 1046, 1.1), (.95, 784, 1.1)]]),
 'non': seq([(0, tone(190, .16, 8, (1, .8, .6, .5))), (.18, tone(140, .3, 7, (1, .8, .6, .5)))]),
 'cloche': tone(2093, 1.3, 3.2, (1, .3, .45, .1)) + tone(2100, 1.3, 3.5, (1,)) * .4,
 'coupe': seq([(0, filt(noise(.07), 3500) * env(T(.07), 45)), (.05, tone(260, .08, 60) + filt(noise(.08), None, 1800) * env(T(.08), 60))]),
 'croc': seq([(i * .045, filt(noise(.05), 700, 6000) * env(T(.05), 75) * a) for i, a in enumerate([1, .7, .85, .5])]),
 'glouglou': seq([(i * .13, sweep(240 + 30 * i, 560 + 40 * i, .1, 22) * np.sin(np.pi * T(.1) / .1)) for i in range(5)]),
 'plouf': seq([(0, filt(noise(.3), 400, 4500) * env(T(.3), 14)), (.06, sweep(180, 700, .14, 16) * env(T(.14), 14))]),
 'pschit': filt(noise(.5), 2500) * env(T(.5), 8),
 'prout': np.sign(sweep(130, 85, .2)) * .6 * env(T(.2), 9) * (1 + .5 * np.sin(2 * np.pi * 38 * T(.2))),
 'tampon': sweep(150, 55, .16) * env(T(.16), 20) * 1.3 + filt(noise(.16), None, 2500) * env(T(.16), 45),
 'copie': np.concatenate([tone(330, .08, 5), filt(noise(.7), 300, 1500) * .5 * np.linspace(.4, 1, int(.7 * SR)) + sweep(200, 520, .7, 2) * .25, tone(880, .15, 12)]),
 'broyeur': filt(np.sign(np.sin(2 * np.pi * 95 * T(.7))) * .5 + noise(.7) * .8, 150, 5000) * np.minimum(1, (0.7 - T(.7)) * 6),
 'bip': tone(1980, .1, 3, (1, .2)),
 'telephone': seq([(i * .05, tone(1400 if i % 2 else 1120, .06, 6)) for i in range(16)]),
 'boing': (lambda x: np.sin(2 * np.pi * np.cumsum(210 + 150 * np.exp(-x * 5) * np.sin(2 * np.pi * 17 * x)) / SR) * env(x, 6))(T(.6)),
 'wouh': (lambda x: sum(filt(2 * ((np.cumsum(330 + 260 * np.sin(np.pi * x / .45)) / SR) % 1) - 1, c * .8, c * 1.2) for c in (600, 1100)) * np.sin(np.pi * x / .45) ** .5)(T(.45)),
 'roule': filt(noise(.9), 120, 900) * np.sin(np.pi * T(.9) / .9) * (1 + .5 * np.sin(2 * np.pi * 21 * T(.9))),
 'rot': (lambda x: filt(2 * ((np.cumsum(95 - 30 * x + 14 * np.sin(2 * np.pi * 27 * x)) / SR) % 1) - 1, 180, 1100) * np.sin(np.pi * x / .5) ** .5)(T(.5)),
 'foudre': seq([(0, filt(noise(1.4), None, 5000) * env(T(1.4), 3.2)), (0, sweep(140, 35, 1.4) * env(T(1.4), 2.6) * 1.4), (.0, filt(noise(.12), 4000) * 1.5)]),
 'moteur': filt(2 * ((np.cumsum(55 + 75 * np.sin(np.pi * T(1.3) / 1.3)) / SR) % 1) - 1 + noise(1.3) * .25, 60, 1400) * np.sin(np.pi * T(1.3) / 1.3) ** .5,
 # boucles
 'friture': loopify(filt(noise(2.2), 1800, 11000) * (.35 + .65 * (np.repeat(rng.random(int(2.2 * 90) + 1), SR // 90)[:int(2.2 * SR)] ** 4))),
 'spray': loopify(filt(noise(1.1), 3500) * .7),
 'souffle': loopify(filt(noise(1.6), 250, 2600) + np.sin(2 * np.pi * 140 * T(1.6)) * .15),
 'tondeuse': loopify(filt(np.sign(np.sin(2 * np.pi * 120 * T(1.12))) * .6 + noise(1.12) * .2, 200, 4200)),
}
for i, (v, f) in enumerate([('a', 190), ('e', 215), ('o', 180), ('i', 235), ('u', 200), ('y', 220)]):
    S[f'bla{i + 1}'] = babble(V[v], f)
import soundfile as sf
for k, x in S.items():
    x = np.asarray(x, float); x = x / (np.max(np.abs(x)) + 1e-9) * .85
    if k not in ('friture', 'spray', 'souffle', 'tondeuse'):
        n = min(len(x) // 4, 160); x[-n:] *= np.linspace(1, 0, n)
    wav = f'/tmp/{k}.wav'; sf.write(wav, x.astype(np.float32), SR)
    subprocess.run(['ffmpeg', '-nostdin', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '4', f'{out}/{k}.ogg'], check=True)
print(len(S), 'sons')
