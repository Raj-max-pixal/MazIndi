"""The drums of the temple festival, made from numbers: cylinder drums (chenda) in two sizes, bronze cymbals, a curved horn. 16 seconds that run round without a seam.
Run: python tools/build_audio_melam.py ; writes game/assets/audio/melam.ogg (needs ffmpeg)."""
import numpy as np, subprocess, os, wave
R = 22050; rng = np.random.default_rng(7); BAR = 2.0; N = int(R * BAR * 8); out = np.zeros(N)
def put(x, t, g):
    i = np.arange(len(x)) + int(t * R); np.add.at(out, i % N, x * g)
def chenda(f, d, hard):
    t = np.arange(int(R * 0.26)) / R; n = rng.standard_normal(len(t)); n = n - np.concatenate([[0], n[:-1]]) * 0.55
    return np.sin(2 * np.pi * f * t * (1 + 0.10 * np.exp(-t * 60))) * np.exp(-t * d) * 0.8 + np.sin(2 * np.pi * f * 1.71 * t) * np.exp(-t * d * 1.5) * 0.35 + n * np.exp(-t * 90) * hard
def cymbal():
    t = np.arange(int(R * 0.5)) / R; return sum(np.sin(2 * np.pi * f * t + k) for k, f in enumerate([2130, 2890, 3410, 4270, 5330, 6120])) / 6 * np.exp(-t * 9)
def horn(f, l):
    t = np.arange(int(R * l)) / R; e = np.clip(t / 0.10, 0, 1) * np.clip((l - t) / 0.25, 0, 1); v = f * (1 + 0.006 * np.sin(2 * np.pi * 5.2 * t) - 0.05 * np.exp(-t * 14)); p = 2 * np.pi * np.cumsum(v) / R
    return sum(np.sin(p * k) / k ** 1.15 for k in range(1, 10)) * e
for b in range(8):
    o = b * BAR; dense = b >= 4
    for k in range(8):                                    # the big drums hold the beat
        for p in range(5): put(chenda(172 + p * 3, 15, 0.35), o + k * 0.25 + rng.normal(0, 0.007), [0.62, 0.26, 0.40, 0.26][k % 4] * (1.25 if k == 0 else 1))
    for k in range(32 if dense else 16):                  # the small ones roll over it
        s = BAR / (32 if dense else 16)
        if not dense and k % 8 in (3, 6): continue
        for p in range(4): put(chenda(325 + p * 7, 26, 0.6), o + k * s + rng.normal(0, 0.005), (0.34 if k % 4 == 0 else 0.17) * (0.85 if dense else 1))
    for k in range(4 if not dense else 8): put(cymbal(), o + k * BAR / (4 if not dense else 8), 0.34 if k % 2 == 0 else 0.20)
    if b in (1, 3, 5, 7): put(horn(233, 0.9), o, 0.10); put(horn(262 if b != 7 else 311, 0.95), o + 0.95, 0.10)
e = np.roll(out, 700) * 0.22 + np.roll(out, 1900) * 0.12; out = np.tanh((out + e) * 0.62); out /= np.abs(out).max() * 1.12
a = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../game/assets/audio/melam'); w = wave.open(a + '.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((out * 32767).astype('<i2').tobytes()); w.close()
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', a + '.wav', '-c:a', 'libvorbis', '-q:a', '3', a + '.ogg'], check=True); os.remove(a + '.wav'); print(os.path.getsize(a + '.ogg'))
