"""Sounds of the church, the mosque and the gurdwara: made here from sines and noise, no samples, no singer, no words.
The call of the mosque is a soft wordless flute line of our own, not a recitation. usage: build_audio_prayer.py <out>"""
import sys, wave, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
OUT = sys.argv[1]; SR = 22050; R = np.random.default_rng(77)
T = lambda s: np.arange(int(s * SR)) / SR
def bp(x, lo, hi): return sosfilt(butter(2, [lo, hi], "band", fs=SR, output="sos"), x)
def hall(x, sec, wet): t = T(sec); ir = bp(R.standard_normal(len(t)), 150, 3500) * np.exp(-t * 4.0 / sec); ir /= np.sqrt((ir ** 2).sum()); return x + wet * fftconvolve(x, ir)[:len(x)]
def save(n, x, g):
    x = x / np.abs(x).max() * g; f = int(.4 * SR); x[-f:] *= np.linspace(1, 0, f); w = wave.open(f"{OUT}/{n}.wav", "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close(); print(n, round(len(x) / SR, 1), "s")

# a cast bell: hum, prime, minor third, fifth, octave
def bell(f, d): t = T(d); return sum(a * np.sin(2 * np.pi * f * k * t + i) * np.exp(-t * q) for i, (k, a, q) in enumerate(((.5, .5, .5), (1, 1., .9), (1.19, .7, 1.2), (1.5, .35, 1.6), (2.0, .8, 1.8), (2.67, .3, 3.), (4.1, .18, 5.)))) * np.minimum(1, t / .003)
x = np.zeros(int(13 * SR))
for i, f in enumerate((262, 220, 262, 220, 262)): y = bell(f, 5.5); a = int(i * 1.9 * SR); x[a:a + len(y)] += y[:len(x) - a] * (1 if i % 2 == 0 else .8)
save("church_bell", hall(x, 2.4, .3), .75)

# flute line: slow, breathing, slides between the notes of our own little scale
def flute(notes, base, total, br):
    n = int(total * SR); f = np.full(n, base); a = np.zeros(n); last = base * 2 ** (notes[0][2] / 12)
    for s, d, k in notes:
        i, j = int(s * SR), min(n, int((s + d) * SR)); u = np.arange(j - i) / SR; to = base * 2 ** (k / 12); f[i:j] = (to + (last - to) * np.exp(-u * 9)) * (1 + .006 * np.sin(2 * np.pi * 4.6 * u) * np.minimum(1, u / .6)); a[i:j] = np.minimum(1, u / .16) * np.minimum(1, (d - u) / .22); last = to
    ph = np.cumsum(f) / SR; y = np.sin(2 * np.pi * ph) + .30 * np.sin(4 * np.pi * ph) + .10 * np.sin(6 * np.pi * ph); return (y + br * bp(R.standard_normal(n), 500, 3000)) * a
N = [(0.2, 2.3, 0), (2.6, .7, 3), (3.3, 3.0, 5), (6.9, .8, 5), (7.7, .7, 7), (8.4, .6, 8), (9.0, 3.2, 7), (12.8, .8, 5), (13.6, .7, 3), (14.3, 3.6, 0)]
save("mosque_call", hall(flute(N, 220., 19.5, .10), 3.2, .55), .55)

# harmonium: reeds a little out of tune with each other, a drone and a slow melody
def reed(f, d, det=1.): t = T(d); return sum(np.sin(2 * np.pi * f * det * h * t + h) / h ** 1.1 for h in range(1, 10)) * np.minimum(1, t / .09) * np.minimum(1, (d - t) / .15)
L = 24.; x = np.zeros(int(L * SR)); put = lambda at, y, g: x.__setitem__(slice(int(at * SR), int(at * SR) + len(y)), x[int(at * SR):int(at * SR) + len(y)] + y[:len(x) - int(at * SR)] * g)
for f in (130.8, 196.): put(0, reed(f, L - .1), .16)
for i, k in enumerate([0, 2, 4, 7, 7, 9, 7, 4, 5, 4, 2, 0, 2, 4, 2, 0]):
    for det in (1., 1.004): put(i * 1.42 + .3, reed(261.6 * 2 ** (k / 12), 1.42, det), .30)
save("harmonium", hall(x * (1 + .10 * np.sin(2 * np.pi * .35 * np.arange(len(x)) / SR)), 1.6, .3), .6)
