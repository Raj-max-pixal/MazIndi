#!/usr/bin/env python3
"""The squeal of a tyre on dry road, made from noise and four gliding tones. Own work. Usage: python3 tools/make_skid.py"""
import numpy as np, wave, pathlib
R = 32000; n = int(R * 0.9); t = np.arange(n) / R; r = np.random.default_rng(4)
def slow(k, a): return np.interp(t, np.linspace(0, 0.9, k), r.normal(0, a, k))
x = np.zeros(n)
for f, a in [(870, 0.5), (1210, 0.34), (1745, 0.22), (2480, 0.10)]: x += a * np.sin(2 * np.pi * np.cumsum(f * (1 + slow(60, 0.018) + 0.02 * np.sin(2 * np.pi * 31 * t))) / R) * (1 + slow(90, 0.3))
w = np.fft.rfft(r.normal(0, 1, n)); q = np.fft.rfftfreq(n, 1 / R); w *= np.exp(-((q - 1500) / 1100) ** 2); y = np.fft.irfft(w, n); y /= np.abs(y).max()
x = np.tanh(1.6 * (x * 0.6 + y * 0.8)) * np.minimum(1, t / 0.05) * np.minimum(1, (0.9 - t) / 0.35); x = (x / np.abs(x).max() * 0.6 * 32767).astype(np.int16)
o = pathlib.Path(__file__).resolve().parents[1] / "game/assets/audio/skid.wav"
with wave.open(str(o), "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes(x.tobytes())
