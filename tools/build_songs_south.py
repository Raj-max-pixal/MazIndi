"""Five more songs of our own for the radio, written out note by note as in build_songs_tamil.py, no samples, no copies.
A rain song, a lullaby, a clapping song for Pongal, a boat song of Kerala and a slow evening song for the north. usage: build_songs_south.py <out> [name...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_songs_tamil as B0
from build_songs_tamil import Tape
def rain():      # Mazhai Thuli: light and quick, five steps of a raga, plucked drops under a flute
    s = Tape(112, 4, 146.8, [0, 2, 4, 7, 11], 106, 201); B = 16 * s.st; q = 0
    A = "3 - 5 - 6 5 3 - g5 - - - . . 3 2 | 3 - 5 - 6 - 7 6 g5 - - - . . . . | 7 - 6 5 6 - 5 3 g5 - 3 2 3 - - - | 2 - 3 2 1 - 0 1 g0 - - - - - . ."; C = "7 - 8 - 7 - 6 5 g7 - - - . . 5 6 | 7 - 8 - 9 - 8 7 g8 - - - - - . . | 9 8 7 - 8 7 6 - 7 6 5 - 6 5 3 - | 2 3 5 - 6 - 5 6 g5 - - - - - . ."; V = "0 - - 2 3 - - 2 3 - 5 - . . . . | 5 - - 3 2 - - 1 g2 - - - . . . . | 3 - - 5 6 - - 5 7 - 6 - 5 - 3 - | 5 - 3 - 2 - 1 - g0 - - - - - . ."
    H = [[0, 2, 3], [3, 5, 6], [1, 3, 5], [0, 2, 3]]; D = ["o..o..o.o..o..o.", "..d..n.d..d..nd.", "h.h.h.h.h.h.h.h."]; F = ["o..o..o.o.oooooo", "d.dnd.dnd.dndndn", "h.h.h.h.h.h.h.h."]
    for part in ["I", "A", "A", "V", "C", "A", "S", "V", "C", "C", "A", "E"]:
        at = q * B
        if at + 4 * B > 104: break
        for b in range(4):
            c = H[b]; drops = [c[(0, 1, 2, 1)[i % 4]] + (5 if i % 8 > 3 else 0) for i in range(8)]
            for i, k in enumerate(drops): s.put(at + b * B + i * 2 * s.st, s.B.pluck(s.f(k, 1), 1.0, .7), .17 if i % 2 else .22, (-.35, .35)[i % 2], .45)
            s.chord(at + b * B, c, B * 1.02, .11)
            if part != "I": s.beat(at + b * B, F if b == 3 else D, .62); s.beat(at + b * B, ["....c.......c..."], .45 if part in "CE" else 0.); s.bass(at + b * B, f"{c[0]} - - {c[0]} . . {c[0]} - {c[1]} - - {c[1]} . . {c[0]} -", .42)
        if part in "AE": s.tune(at, A, "bans", 1., 1, 0, .4)
        if part == "C": s.tune(at, C, "bans", 1., 1, 0, .4); s.tune(at, C, "voice", .55, -1, .15, .4)
        if part == "V": s.tune(at, V, "veena", 1.05, 1, -.1, .4)
        if part == "S": s.tune(at, C, "veena", .8, 1, .2, .4); s.tune(at, V, "nada", .5, 0, -.1, .4)
        q += 4
    return "Mazhai Thuli", s.done(2.6, .50)
def lullaby():      # Aaraaro: slow, in three, the cradle swings; flute and plucked strings, men hum far away
    s = Tape(66, 4, 130.8, [0, 2, 4, 5, 7, 9, 10], 108, 202); B = 12 * s.st; q = 0; s.drone(0, 108, .06)
    A = "4 - - - 5 4 2 - g3 - 4 - | 4 - - - - - . . . . . . | 5 - - - 4 - 3 - 2 - 3 - | g2 - - - - - . . . . . . | 2 - 3 - 4 - 5 - 4 - 3 - | 2 - 1 - g0 - - - . . . . | 1 - 2 - 3 - 2 - 1 - -1 - | g0 - - - - - - - - - . ."; C = "7 - - - 6 - 5 - g6 - 5 - | 4 - - - - - . . . . 4 5 | 7 - - - 8 - 7 - 6 - 5 - | g6 - - - - - . . . . . . | 5 - 4 - 5 - 6 - 5 - 4 - | 3 - 2 - g4 - - - . . . . | 3 - 2 - 1 - 2 - 3 - 1 - | g0 - - - - - - - - - . ."
    H = [[0, 2, 4], [0, 2, 4], [3, 5, 7], [5, 7, 9], [3, 5, 7], [0, 2, 4], [6, 8, 10], [0, 2, 4]]
    for part in ["I", "A", "C", "A", "S", "C", "A"]:
        at = q * B
        for b in range(8):
            c = H[b]; s.chord(at + b * B, c, B * 1.04, .13)
            for i, k in enumerate((c[0], c[1], c[2], c[0] + 7, c[2], c[1])): s.put(at + b * B + i * 2 * s.st, s.B.pluck(s.f(k), 1.8, .45), .22, -.2 + .08 * i, .4)
            if part != "I": s.put(at + b * B, s.B.low(50), .30, 0, .2); s.put(at + b * B + 8 * s.st, s.B.skin(300), .07, .2, .4); s.bass(at + b * B, f"{c[0]} - - - - - - - {c[2]} - - -", .30)
        if part in "AC": s.tune(at, A if part == "A" else C, "bans", .95, 1, 0, .5); s.tune(at, A if part == "A" else C, "voice", .30 if q > 16 else 0., -1, .2, .6)
        if part == "S": s.tune(at, A, "veena", 1.0, 1, -.1, .5)
        q += 8
        if (q + 8) * B > 106: break
    return "Aaraaro", s.done(3.5, .62)
def pongal():      # Pongalo Pongal: women clap in a ring, a reed calls, the drum of the village answers
    s = Tape(132, 3, 155.6, [0, 2, 4, 5, 7, 9, 10], 92, 203); B = 12 * s.st; q = 0
    A = "4 - 4 4 - 5 4 - 2 0 - - | 2 - 2 2 - 4 2 - 1 0 - - | 4 - 4 4 - 5 7 - 5 4 - - | 2 - 4 2 - 1 0 - - . . ."; C = "7 - 7 7 - 8 7 - 5 4 - - | 5 - 5 5 - 7 5 - 4 2 - - | 4 - 5 7 - 8 9 - 8 7 - - | 5 - 4 2 - 1 0 - - . . ."; R = ". . . . . . . . . 0 - 2 | . . . . . . . . . 0 - 1 | . . . . . . . . . 4 - 5 | . . . . . . 0 - 0 0 - -"
    D = ["o..o..o..o..", "P..p.pP..p.p", "...c.....c.."]; D2 = ["o..o.oo..o.o", "P.pp.pPpPp.p", "...c..c..c.c"]; roll = ["o.oo.oo.oooo", "PppPppPpPPPP", "c..c..c.c.cc"]; bs = ["0 - - 0 - - 4 - - 4 - -", "1 - - 1 - - 0 - - 0 - -", "0 - - 0 - - 3 - - 3 - -", "1 - - 1 - - 0 - - 0 - 4"]; H = [[0, 2, 4], [1, 3, 5], [3, 5, 7], [0, 2, 4]]
    for part in ["D", "A", "A", "C", "R", "A", "C", "C", "D", "A", "C", "E"]:
        at = q * B
        if at + 4 * B > 90: break
        for b in range(4):
            s.beat(at + b * B, roll if b == 3 else (D if b % 2 == 0 else D2), .92); s.beat(at + b * B, ["h..h..h..h.."], .8); s.put(at + b * B, s.B.talam(), .05, .2, .3)
            if part != "D": s.bass(at + b * B, bs[b], .5); [s.chord(at + b * B + h * s.st, [k + 7 for k in H[b]], s.st * 2, .07, "keys") for h in (3, 9)]
        if part in "AE": s.tune(at, A, "nada", .9, 0, 0, .25); s.tune(at, R, "voice", 1.5, 0, .1, .3)
        if part in "CE": s.tune(at, C, "nada", .9, 0, -.05, .25); s.tune(at, C, "bans", .5, 1, .25, .3); s.tune(at, R, "voice", 1.5, 0, .1, .3)
        if part == "R": s.tune(at, A, "voice", 1.5, 0, 0, .35); s.tune(at, A, "veena", .5, 1, .25, .3)
        q += 4
    return "Pongalo Pongal", s.done(1.6, .34)
def boat():      # Vallam Kali: a hundred oars in one beat; one man calls, all answer, and it gets faster at the end
    s = Tape(100, 4, 138.6, [0, 2, 4, 5, 7, 9, 11], 100, 204); B = 16 * s.st; q = 0
    A = "4 - 4 - 5 - 4 - 2 - 4 - . . . . | 5 - 5 - 7 - 5 - 4 - 2 - . . . . | 4 - 4 - 5 - 7 - 8 - 7 - . . . . | 5 - 4 - 2 - 1 - 0 - - - . . . ."; R = ". . . . . . . . . . . . 4 5 4 2 | . . . . . . . . . . . . 2 4 2 0 | . . . . . . . . . . . . 7 8 7 5 | . . . . . . . . . . . . 0 - 0 -"; C = "7 - 7 8 9 - 8 7 8 - 7 - . . 5 7 | 8 - 7 5 7 - 5 4 5 - 4 - . . 2 4 | 5 - 5 7 8 - 7 5 7 - 5 - 4 - 2 - | 4 - 5 4 2 - 1 2 0 - - - . . . ."
    oar = ["L.......L.......", "r...r...r...r...", "........c......."]; oar2 = ["L...q.q.L...q.qq", "r.r.r.r.r.r.r.r.", "....c.......c..."]; H = [[0, 2, 4], [3, 5, 7], [4, 6, 8], [0, 2, 4]]
    for part in ["O", "A", "A", "C", "A", "S", "C", "A", "C", "E"]:
        at = q * B
        if at + 4 * B > 98: break
        hot = q >= 20
        for b in range(4):
            s.beat(at + b * B, oar2 if hot or b == 3 else oar, .85); s.beat(at + b * B, ["t...............", "o.......o......."], .9); s.chord(at + b * B, H[b], B, .10)
            if part != "O": s.bass(at + b * B, f"{H[b][0]} - - - . . . . {H[b][0]} - - - . . {H[b][2]} -", .45)
        if part == "O": s.tune(at, "0 - - - 2 - - - g4 - - - - - - - | 5 - - - 4 - 2 - g4 - - - - - - - | 7 - - - 5 - 4 - g5 - - - 4 - - - | 2 - - - 1 - - - g0 - - - - - - -", "bans", .9, 1, 0, .6)
        if part in "AE": s.tune(at, A, "voice", 1.0, 0, 0, .3); s.tune(at, A, "nada", .55, 0, .1, .3); s.tune(at, R, "voice", 1.9, -1, -.1, .35); s.tune(at, R, "voice", 1.3, 0, .2, .35)
        if part in "CE": s.tune(at, C, "bans", .9, 1, 0, .35); s.tune(at, C, "voice", 1.0, 0, .1, .35)
        if part == "S": s.tune(at, C, "veena", 1.0, 1, .1, .4)
        q += 4
    return "Vallam Kali", s.done(2.0, .44)
def evening():      # Shaam ki Baat: harmonium, a soft hand drum, a bowed string that answers; for a late road in the north
    s = Tape(84, 4, 138.6, [0, 2, 3, 5, 7, 9, 10], 104, 205); B = 16 * s.st; q = 0; s.drone(0, 104, .035)
    A = "4 - - 5 4 - 3 2 g3 - - - . . 2 3 | 4 - - 6 5 - 4 3 g4 - - - - - . . | 3 - 4 - 5 - 4 3 2 - 3 - 2 1 0 - | g1 - - 2 1 - 0 - g0 - - - - - . ."; C = "7 - - 8 7 - 6 5 g6 - - - . . 5 6 | 7 - - 9 8 - 7 6 g7 - - - - - . . | 6 - 5 - 6 - 7 6 5 - 4 - 5 4 3 - | g4 - - 3 2 - 1 - g0 - - - - - . ."; N = ". . . . . . . . . . 7 6 5 4 3 - | . . . . . . . . . . 9 8 7 6 5 - | . . . . . . . . . . 4 5 6 5 4 - | . . . . . . . . 0 2 3 4 5 4 2 0"
    K = ["g...n.d.g.g.n.d.", "h...h...h...h...", "......m.......m."]; K2 = ["g.n.n.d.g.gnn.dn", "h...h...h...h...", "......m.......mm"]; H = [[0, 2, 4], [5, 7, 9], [3, 5, 7], [0, 2, 4]]
    for part in ["I", "A", "A", "C", "S", "A", "C", "A"]:
        at = q * B
        if at + 4 * B > 103: break
        for b in range(4):
            c = H[b]; s.chord(at + b * B, c, B * 1.03, .15)
            if part != "I": s.beat(at + b * B, K2 if b == 3 else K, .60); s.bass(at + b * B, f"{c[0]} - - - - - {c[0]} - {c[2]} - - - - - {c[0]} -", .40)
            for i in (0, 6, 10): s.put(at + b * B + i * s.st, s.B.pluck(s.f(c[(i // 2) % 3], 1), 1.5, .5), .13, .35, .4)
        t = {"A": A, "C": C}.get(part)
        if t: s.tune(at, t, "harm", 1.25, 0, 0, .3); s.put(at, s.B.pad([s.f(0)], 1), .0); [s.put(at + i * s.st, s.B.fiddle(s.f(k, 0), d * s.st * .95), .12, .25, .5) for i, d, k, _, _ in B0.read(N)[0]]
        if part in "IS": s.tune(at, A if part == "I" else C, "bans", .85, 1, 0, .5)
        q += 4
    return "Shaam ki Baat", s.done(3.0, .50)
B0.SONGS = {"radio_ta8": rain, "radio_ta9": lullaby, "radio_ta10": pongal, "radio_ml2": boat, "radio_hi2": evening}
if __name__ == "__main__":
    src = open(B0.__file__).read().split('if __name__ == "__main__":')[1]; src = "if True:" + src; exec(compile(src, "main", "exec"), B0.__dict__)
