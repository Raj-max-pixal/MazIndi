"""Engine voices, synthesised cycle by cycle (no samples). usage: build_engines.py <out>
Every voice is a loop of whole engine cycles: one pressure pulse per cylinder, at the crank angle where that cylinder fires, sent through the pipe of its exhaust;
then the breath of the intake, the tick of the valves and, for a diesel, its knock. _i is the engine at rest, _r at work."""
import sys, wave, numpy as np
from scipy.signal import butter, sosfilt, resample
OUT = sys.argv[1]; SR = 22050
# name: (firing angles in degrees of 720, rpm at rest, rpm at work, pipe resonances Hz, sharpness of the pulse, intake, valves, diesel knock, drive)
V = {
 "single": ([0], 1250, 4200, (115, 330, 900), 9, .25, .35, 0, 2.2),              # commuter motorbike
 "thump": ([0], 880, 2700, (62, 170, 640), 7, .42, .18, 0, 2.8),                 # big old single
 "twin": ([0, 270], 1200, 4600, (95, 260, 760), 9, .28, .25, 0, 2.6),            # street bike
 "four_bike": ([0, 180, 360, 540], 1500, 7200, (240, 720, 2100), 8, .42, .20, 0, 2.4),      # racing bike
 "scooter": ([0], 1600, 4800, (170, 520, 1500), 12, .30, .45, 0, 1.5),           # belt drive, soft silencer
 "auto": ([0, 360], 1300, 4300, (210, 610, 1250), 14, .18, .22, 0, 3.4),         # two-stroke putt-putt: fires every turn
 "triple": ([0, 240, 480], 900, 3000, (80, 250, 760), 6, .42, .22, 0, 1.2),      # small car
 "four": ([0, 180, 360, 540], 800, 2900, (75, 210, 640), 5, .22, .16, 0, 1.3),   # family car
 "six": ([0, 120, 240, 360, 480, 600], 680, 2700, (60, 170, 520), 4, .18, .08, 0, 1.1),     # quiet, dear car
 "eight": ([0, 90, 180, 270, 360, 450, 540, 630], 780, 3300, (70, 190, 560), 6, .34, .10, 0, 3.2),   # sports car; the cylinders are uneven below
 "old": ([0, 180, 360, 540], 620, 2300, (70, 200, 620), 7, .40, .34, 0, 1.8),    # saloon of the fifties
 "diesel": ([0, 180, 360, 540], 820, 2500, (68, 180, 520), 7, .20, .20, .55, 1.7),          # jeep, van
 "heavy": ([0, 120, 240, 360, 480, 600], 560, 1700, (48, 125, 360), 7, .30, .14, .60, 2.2), # lorry, bus
 "slow": ([0], 620, 1500, (52, 120, 330), 9, .14, .30, .75, 2.8),                # tractor
}
def bp(x, lo, hi): return sosfilt(butter(2, [lo, hi], "band", fs=SR, output="sos"), x)
def make(n, rpm, work, seed):
    ang, _, _, pipe, sharp, intake, valves, knock, drive = V[n]; R = np.random.default_rng(seed)
    cyc = 120.0 / rpm; k = max(6, int(round(1.6 / cyc))); N = int(round(k * cyc * SR)); c = N / k; x = np.zeros(N); noise = np.zeros(N); kn = np.zeros(N); tick = np.zeros(N); t = np.arange(N)
    def near(at): return (t - at + N / 2) % N - N / 2       # samples from that moment, round the end of the loop
    weight = {"eight": [1, .8, 1, .72, .86, 1, .76, .94], "thump": [1], "twin": [1, .86], "diesel": [1, .9, .96, .86], "old": [1, .84, .93, .88]}.get(n, [1] * len(ang))
    for j in range(k):
        g = 1 + R.normal(0, .05 if work else .13)           # no two cycles are alike
        for a, w in zip(ang, weight):
            at = (j + a / 720) * c + R.normal(0, .004 * c if not work else .0015 * c); d = near(at); w1 = c / sharp / max(1, len(ang) ** .5)
            p = np.where(d >= 0, (d / w1) * np.exp(1 - np.maximum(d, 0) / w1), 0); x += w * g * p; noise += w * g * p
            if knock: kn += w * np.where(d >= 0, np.exp(-d / (SR * .0022)), 0)
            for v in (.30, .62): tick += .7 * np.where(near(at + v * c) >= 0, np.exp(-np.maximum(near(at + v * c), 0) / (SR * .0011)), 0)
    x -= x.mean(); W = R.standard_normal(N); three = lambda s: np.tile(s, 3)                # filters run over three loops, the middle one is kept: no seam
    mid = lambda s: s[N:2 * N]; y = .55 * x / (np.abs(x).max() + 1e-9)
    for i, f in enumerate(pipe): q = mid(bp(three(x), f * .78, f * 1.28)); y += (.9, .55, .42 if work else .2)[i] * q / (np.abs(q).max() + 1e-9)
    b = mid(bp(three(W * (.25 + noise / (noise.max() + 1e-9))), 260, 2600)); y += intake * (1.0 if work else .45) * b / (np.abs(b).max() + 1e-9)
    if knock: q = mid(bp(three(W * kn), 900, 4200)); y += knock * (.8 if work else 1.0) * q / (np.abs(q).max() + 1e-9)
    q = mid(bp(three(W * tick), 2200, 6200)); y += valves * (.4 if work else .8) * q / (np.abs(q).max() + 1e-9)
    h = mid(bp(three(y), 500, 1600)); hh = mid(bp(three(y), 1600, 6000)); y = y + 1.5 * h + 2.2 * hh          # small speakers: what one hears of an engine there lies above 500 Hz
    y = np.tanh(drive * (1.0 if work else .7) * y / (np.abs(y).max() + 1e-9)); y -= y.mean(); y *= (.20 if work else .17) / np.sqrt((y * y).mean()); y = np.clip(y, -.95, .95)
    w = wave.open(f"{OUT}/eng_{n}_{'r' if work else 'i'}.wav", "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes()); w.close(); return y
for i, n in enumerate(V):
    for work in (0, 1):
        y = make(n, V[n][2 if work else 1], work, 40 + i * 2 + work); jump = abs(y[0] - y[-1]) / np.abs(np.diff(y)).max(); print(n, work, round(len(y) / SR, 2), "s seam", round(jump, 2))
# electric: a tooth whine over a soft hum
N = SR * 2; t = np.arange(N) / SR; y = .5 * np.sin(2 * np.pi * 220 * t) + .30 * np.sin(2 * np.pi * 880 * t + .6 * np.sin(2 * np.pi * 3 * t)) + .16 * np.sin(2 * np.pi * 1320 * t) + .2 * np.sin(2 * np.pi * 110 * t); y *= .13 / np.sqrt((y * y).mean())
w = wave.open(f"{OUT}/eng_electric_r.wav", "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes()); w.close()
