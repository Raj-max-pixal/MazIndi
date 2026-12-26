"""Five more Tamil songs for the radio and the music of the trailer. Every tune is written out here note by note, own work, made with own instruments, no samples.
A kuthu for the street, a slow melody, a wedding piece for nadaswaram and thavil, a lofi evening on the roof, and a gana song. usage: build_songs_tamil.py <out> [name...]
A tune is a line of steps: a number is a step of the scale, '-' holds the note, '.' is silence, 'g' before a number slides into it, 'x' shakes it (gamaka)."""
import sys, os, wave, subprocess, tempfile, numpy as np
from scipy.signal import fftconvolve
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_songs import Band, SR, T, env, filt
class Kit(Band):
    def nada(s, f, d, frm=None, shake=0.):      # nadaswaram: double reed, wide bell, breath, slides and shakes
        t = T(d); n = len(t); gl = np.zeros(n) if frm is None else 12 * np.log2(frm / f) * np.exp(-t * 16); sh = shake * np.sin(2 * np.pi * 6.1 * t) * np.minimum(1, t / .08) * np.clip((d - t) / .10, 0, 1); vib = .16 * np.sin(2 * np.pi * 5.4 * t) * np.clip((t - .22) / .3, 0, 1)
        ph = 2 * np.pi * np.cumsum(f * 2 ** ((gl + sh + vib) / 12)) / SR; y = sum(a * np.sin(k * ph + .3 * k) for k, a in ((1, .55), (2, .95), (3, .85), (4, .62), (5, .42), (6, .30), (7, .2), (8, .13), (10, .07)) if f * k < 13000); y += .10 * filt(s.r.standard_normal(n), 1500, 7000) * (1 + np.sin(ph)) * .5
        return np.tanh(y * .8) * env(t, d, .03, .05) * (.86 + .14 * np.minimum(1, t / .2)) * .5
    def bans(s, f, d, frm=None, shake=0.):      # bamboo flute
        t = T(d); n = len(t); gl = np.zeros(n) if frm is None else 12 * np.log2(frm / f) * np.exp(-t * 18); vib = (.13 + shake * .5) * np.sin(2 * np.pi * 4.9 * t) * np.clip((t - .15) / .3, 0, 1); ph = 2 * np.pi * np.cumsum(f * 2 ** ((gl + vib) / 12)) / SR; e = env(t, d, .045, .07)
        air = filt(s.r.standard_normal(n), max(300, f * .9), min(9000, f * 4)); return (np.sin(ph) + .28 * np.sin(2 * ph + .5) + .10 * np.sin(3 * ph) + .13 * air * (.6 + .4 * np.exp(-t * 14))) * e * .8
    def veena(s, f, d, frm=None, shake=0.):
        y = s.pluck(f, max(d, .9), .75); y2 = s.pluck(f * 1.003, max(d, .9), .4); return (y + .6 * y2)
    def voice(s, f, d, frm=None, shake=0.):      # a choir of men on "ohh", for answers; no words
        t = T(d); y = 0
        for q in range(5):
            gl = 0 if frm is None else 12 * np.log2(frm / f) * np.exp(-t * 14); ph = 2 * np.pi * np.cumsum(f * 2 ** ((gl + s.r.normal(0, .09) + .15 * np.sin(2 * np.pi * (5 + .3 * q) * t + q)) / 12)) / SR; saw = sum(np.sin(k * ph) / k for k in range(1, 14)); y = y + saw
        return (filt(y, 420, 760) * 1.3 + filt(y, 900, 1300) * .55 + .16 * filt(y, 2300, 3000)) * env(t, d, .05, .08) * .30
    def keys(s, f, d, frm=None, shake=0.): t = T(d); return (np.sin(2 * np.pi * f * t + 1.1 * np.sin(2 * np.pi * f * t) * np.exp(-t * 3)) + .10 * np.sin(2 * np.pi * f * 7 * t) * np.exp(-t * 14)) * np.exp(-t * 1.5) * env(t, d, .004, .12) * (1 + .10 * np.sin(2 * np.pi * 4.6 * t)) * .6
    def harm(s, f, d, frm=None, shake=0.): return s.harmonium(f, d)
    # drums
    def parai(s, a=1.): t = T(.30); return (np.sin(2 * np.pi * (185 * t + 1.1 * (1 - np.exp(-t * 60)))) * np.exp(-t * 15) + .7 * np.sin(2 * np.pi * 402 * t) * np.exp(-t * 24) + 1.1 * filt(s.r.standard_normal(len(t)), 1300, 6500) * np.exp(-t * 44)) * a
    def rim(s): t = T(.12); return filt(s.r.standard_normal(len(t)), 2200, 9000) * np.exp(-t * 55) + .3 * np.sin(2 * np.pi * 860 * t) * np.exp(-t * 50)
    def thavil_l(s): t = T(.42); return np.sin(2 * np.pi * (92 * t + .9 * (1 - np.exp(-t * 32)))) * np.exp(-t * 9) + .3 * filt(s.r.standard_normal(len(t)), 200, 900) * np.exp(-t * 28)
    def thavil_r(s, f=520.): t = T(.16); return (np.sin(2 * np.pi * f * t) + .6 * np.sin(2 * np.pi * f * 1.52 * t) + .5 * np.sin(2 * np.pi * f * 2.41 * t)) * np.exp(-t * 32) + .8 * filt(s.r.standard_normal(len(t)), 1800, 8000) * np.exp(-t * 80)
    def talam(s): t = T(1.1); return sum(a * np.sin(2 * np.pi * 2510 * k * t) * np.exp(-t * q) for k, a, q in ((1, .8, 3.0), (1.007, .8, 3.0), (2.63, .4, 6), (4.1, .2, 9)))
    def pot(s, f=170.): t = T(.22); return np.sin(2 * np.pi * f * t) * np.exp(-t * 16) + .5 * np.sin(2 * np.pi * f * 4.9 * t) * np.exp(-t * 42) + .3 * filt(s.r.standard_normal(len(t)), 2500, 8000) * np.exp(-t * 90)
    def boom(s): t = T(2.2); return np.sin(2 * np.pi * (43 * t + 2.6 * (1 - np.exp(-t * 14)))) * np.exp(-t * 2.0) + .35 * filt(s.r.standard_normal(len(t)), 60, 500) * np.exp(-t * 6)
    def rise(s, d): t = T(d); return filt(s.r.standard_normal(len(t)), 700, 7000) * (t / d) ** 3 * .6
HIT = {"o": (lambda b: b.low(56) * 1.25, 1.0), "p": (lambda b: b.parai(), .62), "P": (lambda b: b.parai(1.35), .72), "r": (lambda b: b.rim(), .34), "L": (lambda b: b.thavil_l(), .95), "R": (lambda b: b.thavil_r(), .42), "q": (lambda b: b.thavil_r(640), .34), "Q": (lambda b: b.thavil_r(430), .40), "t": (lambda b: b.talam(), .11), "d": (lambda b: b.skin(300), .40), "n": (lambda b: b.skin(415, 22), .32), "g": (lambda b: b.slide(), .75), "c": (lambda b: b.clap(), .42), "h": (lambda b: b.hat(), .16), "s": (lambda b: b.snare(), .34), "k": (lambda b: b.pot(), .50), "K": (lambda b: b.pot(118), .62), "m": (lambda b: b.stick(), .22)}
GAIN = {"nada": .30, "bans": .36, "veena": .50, "voice": .34, "keys": .34, "harm": .30}
def read(line):
    out = []; toks = line.replace("|", " ").split()
    for i, w in enumerate(toks):
        if w == "-": out and out[-1].__setitem__(1, out[-1][1] + 1)
        elif w != ".": sl = "g" in w; sh = "x" in w; out.append([i, 1, int(w.strip("gx")), sl, sh])
    return out, len(toks)
class Tape:
    def __init__(s, bpm, per, key, sc, secs, seed): s.B = Kit(seed); s.st = 60 / bpm / per; s.key = key; s.sc = sc; s.L = int(secs * SR); s.dry = np.zeros((s.L, 2)); s.wet = np.zeros(s.L)
    def f(s, k, o=0): n = len(s.sc); return s.key * 2 ** ((s.sc[k % n] + 12 * (k // n + o)) / 12)
    def put(s, at, y, g, pan=0., w=.15, hum=.003):
        i = max(0, int((at + s.B.r.normal(0, hum)) * SR)); y = y[:max(0, s.L - i)]; s.dry[i:i + len(y), 0] += y * g * (1 - max(0, pan)); s.dry[i:i + len(y), 1] += y * g * (1 + min(0, pan)); s.wet[i:i + len(y)] += y * g * w
    def tune(s, at, line, inst, g=1., o=0, pan=0., w=.3, legato=.97, third=0):
        L, n = read(line); last = None
        for i, d, k, sl, sh in L:
            fr = s.f(k + third, o); du = d * s.st * legato; du = min(max(du, .10), 4.5); y = getattr(s.B, inst)(fr, du, s.f(k + third - 1, o) if sl else (last if last and abs(np.log2(last / fr)) < .35 and inst != "keys" else None), .55 if sh else 0.); s.put(at + i * s.st, y, GAIN[inst] * g, pan, w); last = fr
        return n * s.st
    def beat(s, at, lines, g=1., swing=0.):
        for j, l in enumerate(lines):
            for i, h in enumerate(l.replace("|", "")):
                if h != ".": f, a = HIT[h]; acc = 1.0 if i % 4 == 0 else .82; s.put(at + (i + (swing if i % 2 else 0)) * s.st, f(s.B), a * g * acc * s.B.r.uniform(.88, 1.06), (0, .22, -.24, .12)[j % 4], .10, .004)
    def drone(s, a, b, g=.05): t = T(b - a); r = s.key / 2; y = sum(q * np.sin(2 * np.pi * r * k * t + p) * (1 + .25 * np.sin(2 * np.pi * w * t)) for k, q, w, p in ((1, .8, .21, 0), (1.5, .5, .33, 1), (2, .7, .17, 2), (3, .18, .27, .4), (4, .16, .4, 3))); s.put(a, y * env(t, b - a, 1.2, 1.5), g, 0, .2)
    def chord(s, at, ks, d, g=.10, inst="pad"): s.put(at, s.B.pad([s.f(k) for k in ks], d) if inst == "pad" else sum(s.B.keys(s.f(k), d) for k in ks), g, .2 if int(at) % 2 else -.2, .3)
    def bass(s, at, line, g=.5):
        L, n = read(line)
        for i, d, k, _, _ in L: s.put(at + i * s.st, s.B.bass(s.f(k, -1), min(d * s.st, 1.4)), g, 0, .02)
    def done(s, tail=2.0, rev=.42, lo=36, hi=14500, drive=1.15):
        r = s.B.r; N = int(1.7 * SR); w = np.stack([fftconvolve(s.wet, filt(r.standard_normal(N) * np.exp(-T(1.7)[:N] * 3.8), 280, 6000))[:s.L] for _ in (0, 1)], 1); w *= rev * np.sqrt((s.dry ** 2).mean() / max(1e-9, (w ** 2).mean())); y = s.dry + w; y = np.stack([filt(y[:, i], lo, hi, 2) for i in (0, 1)], 1); y /= np.percentile(np.abs(y), 99.7); y = np.tanh(y * drive); y *= .86 / np.abs(y).max(); e = int(tail * SR); y[-e:] *= np.linspace(1, 0, e)[:, None]; return y
def kuthu():      # six quavers in a bar, two bars make the call of the drums
    bar = 12; s = Tape(140, 3, 164.8, [0, 2, 3, 5, 7, 9, 10], 96, 101); B = bar * s.st
    D = ["o..o..o.o...", "P.pp.pP.pppp", "r.rr.rr.rr.r"]; D2 = ["o..o.oo..o.o", "P.ppPpP.pPpp", "r.rr.rr.rr.r"]; roll = ["o..o..oooooo", "PppPppPpPpPP", "............"]
    A = "4 - 4 5 - 4 3 - 2 0 - - | 2 - 3 4 - 3 g2 - - . . . | 4 - 4 5 - 4 7 - 6 5 - 4 | 3 2 0 2 - 1 0 - - . . ."; A2 = "4 - 4 5 - 4 3 - 2 0 - - | 2 - 3 4 - 3 g2 - - . . . | 4 - 5 7 - 7 8 - 7 6 5 4 | 3 4 3 2 - 1 0 - - - . ."
    C = "7 - 7 7 - 6 5 - 6 7 - - | 8 - 7 6 - 5 g6 - - . . . | 7 - 7 7 - 6 5 - 4 3 - 4 | 5 4 3 2 3 4 0 - - . . ."; R = "0 . 0 2 . 3 4 . 4 3 . 2 | 0 . 0 2 . 3 4 - - 4 . . | 7 . 7 6 . 5 4 . 5 4 . 3 | 2 3 4 3 2 1 0 - - . . ."; ans = ". . . . . . . . . . . . | . . . . . . 4 - 3 2 - 0 | . . . . . . . . . . . . | . . . . . . 0 - 2 4 - 0"
    bs = "0 - - 0 . 0 0 - - 4 - - | 3 - - 3 . 3 4 - - 4 - - | 0 - - 0 . 0 5 - - 5 - - | 4 - - 4 . 4 0 - - 0 - 4"; q = 0
    for part in ["d", "D", "A", "A2", "C", "A2", "R", "D", "C", "C", "A2", "R", "E"]:
        at = q * B; full = part not in "dD"
        for b in range(4): s.beat(at + b * B, roll if b == 3 else (D if b % 2 == 0 else D2), 1.0 if part != "d" else .8); s.beat(at + b * B, ["......c.....", "h..h..h..h.."], 1.1 if full else .7)
        if part == "D": s.tune(at, R, "veena", .7, 0, .2); s.tune(at, ans, "voice", 1.1)
        if full:
            s.bass(at, bs, .55)
            for b, ch in enumerate(([0, 2, 4], [3, 5, 7], [5, 7, 9], [4, 6, 8])): [s.chord(at + b * B + h * s.st, [k + 7 for k in ch], s.st * 2, .10, "keys") for h in (3, 9)]
            t = {"A": A, "A2": A2, "C": C, "R": R, "E": A2}[part]; s.tune(at, t, "nada" if part != "R" else "bans", 1.0, 1 if part == "R" else 0, 0, .25); s.tune(at, ans, "voice", 1.25)
            if part in ("C", "E"): s.tune(at, t, "voice", .8, -1); s.tune(at, t, "nada", .35, 0, .3, third=2)
        q += 4
    return "Theru Kuthu", s.done(1.2, .30)
def melody():      # Nila Mazhai: slow, a flute over plucked chords and long strings
    s = Tape(80, 4, 138.6, [0, 2, 4, 5, 7, 9, 11], 112, 102); B = 16 * s.st
    A = "4 - - 5 4 - 2 - g4 - - - . . 2 3 | 4 - - 6 5 - 4 - g3 - - - - . . . | 3 - - 4 5 - 7 - 6 - 5 - 4 - 3 - | g4 - - 3 2 - 1 - g0 - - - - - . ."; C = "7 - - 8 9 - 8 - g7 - - - . . 6 7 | 8 - - 7 6 - 5 - g6 - - - - . 4 5 | 6 - 7 - 8 - 7 - 5 - 4 - 3 - 5 - | 4 - - 3 2 - 4 - g3 - - 2 0 - - -"; V = "0 - 2 - 4 - - 3 2 - - - . . 0 2 | 4 - 5 - 7 - - 5 g4 - - - . . . . | 5 - 4 - 3 - 2 - 3 - 5 - 4 - - - | 2 - 3 - 4 - 1 - g0 - - - - - . ."
    H = [[0, 2, 4], [5, 7, 9], [3, 5, 7], [4, 6, 8]]; Hc = [[0, 2, 4], [4, 6, 8], [5, 7, 9], [3, 5, 7]]; soft = ["o.....o...o.....", "..d.n.d...d.n.dd", "h...h...h...h..."]; q = 0
    for part in ["I", "A", "A", "C", "V", "A", "S", "C", "A"]:
        at = q * B; hs = Hc if part in "CS" else H
        for b in range(4):
            ch = hs[b] if b < 3 or part in "I" else [4, 6, 8] if part != "A" else [0, 2, 4]; s.chord(at + b * B, ch, B * 1.04, .16); s.put(at + b * B, s.B.fiddle(s.f(ch[2]), B * .98), .055, .3, .5); s.put(at + b * B, s.B.fiddle(s.f(ch[0] + 7), B * .98), .045, -.3, .5)
            for i, k in enumerate((0, 2, 4, 7, 4, 2, 4, 2)): n = ch[0] + (0, 2, 4, 7)[(0, 1, 2, 3, 2, 1, 2, 1)[i]]; s.put(at + b * B + i * 2 * s.st, s.B.pluck(s.f(n), 1.6, .55), .24, -.25, .3)
            if part != "I": s.beat(at + b * B, soft, .62); s.bass(at + b * B, f"{ch[0]} - - - - - {ch[0]} - {ch[2]} - - - {ch[0]} - - -", .42)
        if part in "AC": s.tune(at, A if part == "A" else C, "bans", 1., 1, 0, .4); (q > 12) and s.tune(at, A if part == "A" else C, "voice", .30, 0, .2, .4)
        if part == "V": s.tune(at, V, "veena", 1.0, 1, .1, .4)
        if part == "S": s.tune(at, C, "veena", .9, 1, -.1, .4); s.tune(at, V, "bans", .35, 1, .3, .5)
        q += 4
    return "Nila Mazhai", s.done(3.0, .55)
def wedding():      # Thirumana Naal: free opening over the drone, then nadaswaram and thavil answer one another faster and faster
    s = Tape(108, 4, 146.8, [0, 2, 4, 7, 11], 104, 103); B = 16 * s.st; s.drone(0, 104, .075)
    s.tune(.6, "0 - - 1 g2 - - - - - x2 - 3 - - - - . . . 2 3 4 g5 - - - - - - - x5 - - 4 3 - 2 - g3 - - - - . . . 5 6 7 g8 - - - - - 7 6 5 - x4 - 5 - - - - - . .", "nada", 1.05, 0, 0, .55)
    P = "0 1 2 3 5 - 4 3 g2 - 1 2 3 - - - | 5 4 3 4 5 - 7 6 g5 - 4 3 2 - - - | 3 - 5 4 3 2 1 2 3 - 2 1 0 - 1 2 | 0 1 2 3 4 3 2 1 g0 - - - - - . ."; A = "5 - 5 6 7 - 6 5 g7 - - 6 5 - 4 5 | 7 - 8 7 6 5 4 5 g7 - - - - - . . | 8 7 6 5 7 6 5 4 6 5 4 3 5 4 3 2 | 3 - x4 - 5 - 4 3 g5 - - - - - . ."
    F = "0 1 2 3 4 5 4 3 2 3 4 5 6 7 6 5 | 7 6 5 4 5 4 3 2 3 2 1 0 1 2 3 4 | 5 5 4 5 7 7 6 7 8 8 7 8 7 6 5 4 | 3 4 5 4 3 2 1 2 g0 - - - - - . ."
    TH = [["L..RL.R.L..RL.RR", "..Q...q...Q..q.."], ["L.RRL.RqL.RqLRqR", "Q...Q...Q..QQ.Q."]]; fast = ["LRqRLRqRLRqRLRqR", "Q..QQ..QQ..QQQQQ"]; end = ["L..L..L.LRqRLRqR", "Q..Q..Q.Q.Q.QQQQ"]; t0 = 17 * B * .25 + 6.0; q = 0
    for part in ["P", "P", "A", "T", "A", "P", "F", "T", "F"]:
        at = t0 + q * B
        for b in range(4): hot = part in "TF"; s.beat(at + b * B, end if b == 3 else (fast if hot and b % 2 else TH[b % 2]), 1.05 if part == "T" else .80); s.beat(at + b * B, ["t...t...t...t..."], 1.0)
        if part != "T": t = {"P": P, "A": A, "F": F}[part]; s.tune(at, t, "nada", 1.0, 0, -.08, .4); s.tune(at + .012, t, "nada", .55, 0, .3, .4)
        else: s.tune(at, "0 - - - - - - - - - - - - - - - | . . . . . . . . . . . . . . . . | 5 - - - - - - - - - - - - - - - | . . . . . . . . 3 4 5 7 5 4 3 2", "nada", .45, 0, 0, .5)
        q += 4 if part != "T" else 4
        if t0 + (q + 4) * B > 104: break
    s.put(t0 + q * B, s.B.nada(s.f(5), 2.6), .3, 0, .5); s.put(t0 + q * B, s.B.thavil_l(), 1.2); s.put(t0 + q * B, s.B.talam(), .3); s.L = min(s.L, int((t0 + q * B + 4.5) * SR)); s.dry = s.dry[:s.L]; s.wet = s.wet[:s.L]
    return "Thirumana Naal", s.done(2.0, .46)
def lofi():      # Mottai Maadi: evening on the flat roof, warm keys, a lazy drum, a little dust on the record
    s = Tape(74, 4, 130.8, [0, 2, 3, 5, 7, 9, 10], 106, 104); B = 16 * s.st; H = [[0, 2, 4, 6, 8], [3, 5, 7, 9], [6, 8, 10, 12], [4, 6, 8, 10]]; dr = ["o.....o.o.......", "....s.......s..m", "h.h.h.hhh.h.h.h."]
    M = ". . 4 - 6 - 5 4 g4 - - - . . 2 3 | 4 - - 3 2 - 0 - g1 - - - - . . . | . . 6 - 8 - 7 6 g6 - - - . 4 5 6 | 7 - 6 5 4 - 3 - g4 - - - - - . ."; N = "8 - - 7 6 - 4 - g6 - - - . . . . | 7 - - 6 5 - 3 - g5 - - - . . 4 5 | 6 - 5 - 4 - 2 - 4 - 3 - 2 - 0 - | g1 - - 2 0 - - - - - - - . . . ."; q = 0
    for part in ["I", "M", "K", "N", "M", "K", "N", "M"]:
        at = q * B
        for b in range(4):
            c = H[b]; [s.put(at + b * B + j * .012 + d, s.B.keys(s.f(k), B * (.56 if d == 0 else .4)), .125 if d == 0 else .09, (-.25, .1, .25, -.1, .2)[j], .25) for d in (0, 10 * s.st) for j, k in enumerate(c)]
            if part != "I": s.beat(at + b * B, dr, .72, .22); s.bass(at + b * B, f"{c[0]} - - - . . {c[0]} - {c[0]} - - - . {c[2]} - -", .5)
            if part == "K": s.beat(at + b * B, ["..d.n...d..dn.d."], .5, .22)
        if part == "M": s.tune(at, M, "bans", .72, 1, .1, .5)
        if part == "N": s.tune(at, N, "veena", .75, 1, -.12, .45); s.tune(at, N, "bans", .25, 1, .3, .6)
        if part == "K": s.tune(at, M, "keys", .8, 1, .2, .5)
        q += 4
    r = s.B.r; n = s.L; dust = np.zeros(n); i = r.integers(0, n - 200, int(n / SR * 7)); dust[i] = r.uniform(-1, 1, len(i)) * r.random(len(i)) ** 2; dust = filt(dust, 900, 6000) * 1.4 + filt(r.standard_normal(n), 300, 5000) * .006; y = s.done(3.0, .45, 45, 6200, 1.05); wob = np.arange(n) + 26 * np.sin(2 * np.pi * .55 * np.arange(n) / SR) + 5 * np.sin(2 * np.pi * 6.3 * np.arange(n) / SR); y = np.stack([np.interp(wob, np.arange(n), y[:, k]) for k in (0, 1)], 1); y += dust[:, None] * .18; e = int(3 * SR); y[-e:] *= np.linspace(1, 0, e)[:, None]; return "Mottai Maadi", y * .92 / max(.92, np.abs(y).max())
def gana():      # Kadal Kaathu Gana: harmonium, clay pot, claps, a lead that calls and men who answer
    bar = 12; s = Tape(104, 3, 146.8, [0, 1, 4, 5, 7, 8, 10], 112, 105); B = bar * s.st; K = ["K..k.kK.k.kk", "m.mm.mm.mm.m", "......c....c"]; K2 = ["K.kk.kK.kkkk", "m.mm.mm.mm.m", "...c..c..c.c"]
    A = "4 - 4 4 - 3 g4 - 5 4 - - | 3 - 3 3 - 2 1 - 2 0 - - | 4 - 4 6 - 5 4 - 3 2 - 3 | g4 - 3 2 - 1 0 - - . . ."; C = "7 - 7 7 - 8 g7 - 6 5 - - | 6 - 6 6 - 7 6 - 5 4 - - | 5 - 6 5 - 4 3 - 4 3 - 2 | g4 - 3 2 - 1 0 - - . . ."; R = ". . . . . . . . . 4 5 4 | . . . . . . . . . 0 1 0 | . . . . . . . . . 2 3 2 | . . . . . . 0 - - 0 - -"; I = "0 1 2 3 - 2 1 - 0 -1 - 0 | 1 2 3 4 - 3 2 - 1 2 - - | 4 5 6 7 - 6 5 - 4 5 - 4 | 3 4 3 2 1 0 1 - 1 0 - -"
    bs = "0 - - . . 0 0 - - . . . | 1 - - . . 1 0 - - . . . | 0 - - . . 0 3 - - . . . | 1 - - . . 1 0 - - 0 - -"; q = 0; s.drone(0, 112, .03)
    for part in ["H", "I", "A", "A", "C", "I", "A", "C", "C", "I", "E"]:
        at = q * B
        for b in range(4):
            if part != "H": s.beat(at + b * B, K2 if b == 3 or part in "IE" else K, .95); s.beat(at + b * B, ["o.....o..o.."], .75)
            for h in range(0, 12, 6): s.put(at + (b * 12 + h) * s.st, s.B.harmonium(s.f(([0, 2, 4], [1, 3, 5], [0, 2, 4], [1, 3, 5])[b][h // 6]), 6 * s.st), .10, -.3, .2)
        if part == "H": s.tune(at, I, "harm", 1.2, 0, 0, .35); s.beat(at + 3 * B, ["K.kkK.kkKkkk"], .9)
        if part != "H": s.bass(at, bs, .5)
        if part == "I": s.tune(at, I, "harm", 1.1, 1, 0, .3); s.tune(at, I, "veena", .5, 0, .3, .3)
        if part in "AE": s.tune(at, A, "nada", .62, 0, 0, .2); s.tune(at, A, "harm", .7, 0, .2, .2); s.tune(at, R, "voice", 1.5, 0, 0, .3)
        if part in "CE": s.tune(at, C, "nada", .62, 0, 0, .2); s.tune(at, C, "harm", .7, 0, -.2, .2); s.tune(at, R, "voice", 1.5); s.tune(at, C, "voice", .5, -1)
        q += 4
    return "Kadal Kaathu", s.done(1.6, .30)
def trailer():      # 21 and a half bars at 112: every cut of the pictures falls on a stroke (systems/trailer.gd)
    s = Tape(112, 4, 138.6, [0, 1, 4, 5, 7, 8, 11], 21.5 * 60 / 112 * 4, 106); B = 16 * s.st; s.drone(0, 46, .10)
    for c in (3, 6, 9, 11, 16, 18): s.put(c * B, s.B.boom(), 1.25, 0, .5, 0); s.put(c * B - 1.1, s.B.rise(1.1), .30, 0, .2, 0); s.put(c * B, s.B.talam(), .16, 0, .6, 0)
    s.put(0, s.B.boom(), .7, 0, .6, 0)
    s.tune(0, "0 - - - 4 - - - g7 - - - - - 6 5 | 4 - - 5 4 - 2 - g4 - - - - - - - | 5 - 4 - 2 - 1 - g0 - - - - - - -", "bans", .85, 1, 0, .8); s.tune(0, "0 . 4 . 7 . 4 . 0 . 4 . 7 . 4 . | 0 . 4 . 7 . 4 . 1 . 5 . 8 . 5 . | 0 . 4 . 7 . 4 . 0 . 4 . 7 8 9 11", "veena", .40, 0, .3, .5)
    for b in range(3, 6): s.beat(b * B, ["L.....L...L.....", "..q...R...q.R.qR", "h.h.h.h.h.h.h.h."], .75); s.bass(b * B, "0 0 . 0 0 0 . 0 0 0 . 0 1 1 . 1", .5)
    s.tune(3 * B, "7 - - 6 7 - 5 - g4 - - - . . 4 5 | 7 - - 8 7 - 5 - g4 - - - 2 - 1 - | 4 - 5 - 7 - 8 - 9 - 8 - 7 - 8 9", "veena", .9, 0, 0, .5); s.tune(3 * B, "0 - - - - - - - - - - - - - - - | 1 - - - - - - - - - - - - - - - | 0 - - - - - - - 4 - - - - - - -", "voice", 1.1, -1, 0, .6)
    for b in range(6, 9): s.chord(b * B, [[0, 2, 4], [5, 7, 9], [1, 3, 5]][b - 6], B, .22); s.beat(b * B, ["o.......o.......", "....d.n.....d.dn"], .5)
    s.tune(6 * B, "9 - 8 - 7 - - - . . 5 6 7 - - - | 5 - 4 - g2 - - - . . 1 2 4 - - - | 5 - 4 - 2 - 1 - 2 - - - 4 5 7 8", "bans", .8, 1, 0, .8)
    for b in range(9, 11): s.beat(b * B, ["m.m.m.m.m.m.mmmm", "o...o...o...o.oo"], .8); s.bass(b * B, "0 . . 0 . . 0 . 0 . . 0 . . 1 .", .5); s.tune(b * B, "7 . 7 . 8 . 7 . 5 . 7 . 8 9 8 7", "veena", .55, 1, .2, .4)
    for b in range(11, 16): s.beat(b * B, ["LRqRLRqRLRqRLRqR" if b % 2 else "L.RRLRqRL.RRLRqR", "P..p..P.p.P.P.pp", "o...o...o...o..."], .92); s.beat(b * B, ["....c.......c..."], .9); s.bass(b * B, "0 0 0 0 0 0 1 0 0 0 0 0 4 4 1 1", .55)
    s.tune(11 * B, "7 - 7 8 g9 - 8 7 5 - 7 - 4 - - - | 7 - 7 8 g9 - 11 9 8 - 7 - g8 - - - | 9 - 9 8 7 - 8 7 5 - 4 5 7 - - - | 8 9 8 7 5 7 5 4 2 4 2 1 g0 - - - | 4 - 5 - 7 - 8 - 9 - 11 - 12 - 13 -", "nada", 1.15, 0, 0, .35); s.tune(11 * B, "0 - - - - - - - 4 - - - - - - - | 1 - - - - - - - 5 - - - - - - - | 0 - - - - - - - 4 - - - - - - - | 1 - - - - - - - 0 - - - - - - - | 4 - - - - - - - 5 - - - 6 - - -", "voice", 1.5, 0, 0, .5)
    s.tune(16 * B, "7 - - - - - - - 4 - 5 - 7 - 8 - | g7 - - - - - - - - - - - - - - -", "bans", .9, 1, 0, .8); s.beat(16 * B, ["o.....o.o.....o."], .7); s.beat(17 * B, ["o.....o.oooooooo", "........PpPpPPPP"], .9); [s.chord((16 + i) * B, [[5, 7, 9], [4, 6, 8]][i], B, .24) for i in (0, 1)]
    s.chord(18 * B, [0, 2, 4, 7], 3.2 * B, .34); s.tune(18 * B, "0 2 4 7 9 11 14 - - - - - - - - -", "veena", 1.1, 0, 0, .8); s.tune(18 * B, "7 - - - - - - - - - - - - - - - - - - - - - - - - - - - - -", "nada", .55, 0, .15, .7); s.tune(18 * B, "0 - - - - - - - - - - - - - - - - - - - - - - - - - - - - -", "voice", 1.6, 0, -.1, .7); [s.put(18 * B + d, s.B.bell(f), .10, 0, .8) for d, f in ((0, 1108), (.25, 1663), (.5, 2217))]
    return "MAZINDI", s.done(2.6, .55)
SONGS = {"radio_ta3": kuthu, "radio_ta4": melody, "radio_ta5": wedding, "radio_ta6": lofi, "radio_ta7": gana, "trailer": trailer}
if __name__ == "__main__":
    out = sys.argv[1]
    for n in sys.argv[2:] or list(SONGS):
        title, y = SONGS[n](); q = np.abs(y).max(1); live = np.nonzero(q > .004)[0][-1] + int(.3 * SR); y = y[:live] if n != "trailer" else y; p = os.path.join(tempfile.mkdtemp(), "a.wav"); w = wave.open(p, "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes()); w.close()
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", p, "-c:a", "libvorbis", "-q:a", "1.5", "-metadata", "title=" + title, f"{out}/{n}.ogg"], check=True); os.remove(p)
        W = int(4 * SR); lv = [round(float(np.sqrt((y[i:i + W] ** 2).mean())), 2) for i in range(0, len(y) - W, W)]; print(n, title, round(len(y) / SR, 1), "s", os.path.getsize(f"{out}/{n}.ogg") // 1024, "KB levels", lv, flush=True)
