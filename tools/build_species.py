"""Bodies for the many species: birds of nine builds and four-legged animals of fourteen builds.
usage: python build_species.py <out dir> [names]
COLOR_0 holds zones instead of colours: r = back, g = belly, b = head, a = marking or wing, the rest = legs, beak, hooves. The game mixes one palette for each species."""
import sys
names = sys.argv[2:]; sys.argv = [sys.argv[0], sys.argv[1], "none"]
from build_animals import *
from build_animals import Animal
import numpy as np


def patch(v, p):
    x, y, z = v.T
    if p == "stripes": return step(.55, .85, np.sin(z * 34 / p_size[0] + noise(v, 7 / p_size[0], 3) * 1.7 + np.abs(x) * 6 / p_size[0]))
    if p == "patches": return step(.25, .5, noise(v, 5.5 / p_size[0], 8))
    if p == "spots":
        q = np.stack([np.abs(x) + y * .2, y, z], 1) * 13. / p_size[0]; b = np.full(len(v), 9.)
        for d in np.ndindex(2, 2, 2):
            k = np.floor(q - .5) + d; o = np.modf(np.abs(np.sin(k @ np.array([[12.9, 39.3, 73.1], [78.2, 11.1, 52.2], [37.7, 83.1, 9.2]])) * 4375.85))[0]; b = np.minimum(b, np.linalg.norm(q - (k + .2 + .6 * o), axis=1))
        return step(.36, .28, b)
    if p == "saddle": return step(.45, .7, y / y.max() + noise(v, 8 / p_size[0], 2) * .05)
    if p == "bands": return step(.2, .7, np.sin(z * 60 / p_size[0]))
    return np.zeros(len(v))


p_size = [1.]
def beast(name, a, hoof, pattern, size=1., nose=.10):
    def colour(v, n, D, s):
        b = np.array([q[0] for q in s.prims])[D.argmin(1)]; x, y, z = v.T; H = y.max(); p_size[0] = size; hd = np.array([q.startswith("head") or q.startswith("ear") for q in b], float); leg = np.array([q[:2] in ("fl", "fp", "hl", "hp") for q in b], float); tail = np.array([q in ("tail3",) for q in b], float)
        ze = z[hd > 0]; m = step(ze.max() - (ze.max() - ze.min()) * nose, ze.max() - (ze.max() - ze.min()) * nose * .5, z) * hd; f = np.maximum(step(hoof, hoof * .8, y), m); bel = np.maximum(step(.30, .80, -n[:, 1]) * (1 - leg), leg * step(.25, .7, -n[:, 1])) * (1 - hd)
        neck = step(.0, .6, n[:, 2]) * step(.03, .0, np.abs(x) - .02 * size) * (1 - hd) * (1 - leg); bel = np.maximum(bel, neck * .8); A = patch(v, pattern) * (1 - f) * (1 - hd * .7) * (1 - bel * .7); A = np.maximum(A, tail * (1 - f)); r = (1 - hd) * (1 - bel)
        k = (1 - f) * (1 - A); return np.stack([r * k, (1 - hd) * bel * k, hd * k, A], 1).clip(0, 1)
    a.name, a.colour, a.step = name, colour, a.step * 1.3; return a


def fowl(name, k, neck, tail, legl, bill=(2., .42, .12, -.35), head=1., tail_r=.02, tail_up=.1, bib=False):
    """bill = length in head radii, thickness at the root, at the tip, how far it bends down."""
    a = bird(name, k, neck, tail, legl, lambda c, v, n, q: c, tail_r=tail_r, tail_up=tail_up); h = legl + k; hd = np.array([0, h + k * .55 + neck, k * 1.05 + neck * .25]); r = k * .34; P = a.prims; R = r * head
    P[2] = P[2][:3] + (k * .32, min(R, r) * .72); P[3] = ("head", tuple(hd), tuple(hd + [0, 0, R * .3]), R, R * .88); m = hd + [0, -R * .1 + bill[3] * R * .35, R * (.8 + bill[0]) * .6 + R * .2]; e = hd + [0, -R * .1 + bill[3] * R, R * (.8 + bill[0])]
    P[4] = ("head", tuple(hd + [0, -R * .1, R * .8]), tuple(m), R * bill[1], R * (bill[1] + bill[2]) * .5, .75); P.append(("head", tuple(m), tuple(e), R * (bill[1] + bill[2]) * .5, R * bill[2], .75)); a.eye = (tuple(hd + [R * .75, R * .18, R * .38]), R * (.24 if head < 1.4 else .30), a.eye[2])
    def colour(v, n, D, s):
        w = D.argmin(1); b = np.array([q[0] for q in s.prims])[w]; x, y, z = v.T; wing = np.array([q.startswith("wing") for q in b], float); tl = (b == "tail1").astype(float); beak = np.isin(w, [4, len(s.prims) - 1]).astype(float) * step(hd[2] + R * .72, hd[2] + R * .95, z)
        leg = step(legl * .72, legl * .6, y); f = np.maximum(beak, leg); hh = ((b == "head") & (y > h + k * .62 + neck * (.45 if neck > .1 else .0))).astype(float) * (1 - f); bel = step(.12, .55, n[:, 2] * .7 - n[:, 1] * .75) * (1 - hh) * (1 - wing) * (1 - tl) * (1 - f); A = np.maximum(wing, tl * .85) * (1 - f)
        return np.stack([(1 - hh) * (1 - bel) * (1 - f) * (1 - A), bel, hh * (1 - A), A], 1).clip(0, 1)
    a.colour = colour; return a


def horns(*seg):
    """One horn as points from the top of the head: (out, up, back) and its radius."""
    def f(n1, x): p = [np.array(n1) + [x * q[0], q[1], -q[2]] for q in seg]; return [("head", tuple(p[i]), tuple(p[i + 1]), seg[i][3], seg[i + 1][3]) for i in range(len(p) - 1)]
    return f


C = lambda c, v, n, q: c
E_ = lambda r=.17: (r, (.10, .05, .03))
B = {
    "b_song": lambda: fowl("b_song", .034, .008, .055, .026, (1.1, .36, .10, -.12), 1.25, .009, .0),
    "b_long": lambda: fowl("b_long", .045, .014, .19, .036, (1.4, .40, .12, -.30), 1.1, .012, -.18),
    "b_king": lambda: fowl("b_king", .050, .004, .05, .018, (3.6, .40, .12, .0), 1.75, .016, .0),
    "b_wader": lambda: fowl("b_wader", .100, .30, .08, .36, (4.6, .36, .10, -.35), .95, .030, -.05),
    "b_duck": lambda: fowl("b_duck", .115, .075, .07, .050, (2.0, .46, .34, -.30), 1.1, .030, .25),
    "b_hawk": lambda: fowl("b_hawk", .110, .018, .17, .085, (1.0, .50, .12, -.75), 1.15, .048, -.10),
    "b_owl": lambda: fowl("b_owl", .085, -.012, .07, .045, (.5, .30, .12, -.55), 2.0, .036, -.15),
    "b_quail": lambda: fowl("b_quail", .070, .022, .045, .055, (.9, .34, .12, -.25), 1.0, .022, -.05),
    "b_horn": lambda: fowl("b_horn", .115, .060, .32, .075, (4.4, .74, .16, -1.5), 1.2, .040, -.20),
    "q_dog": lambda: beast("q_dog", dog(), .010, "patches", .55, .07),
    "q_cat": lambda: beast("q_cat", cat(), .005, "stripes", .42, .07),
    "q_deer": lambda: beast("q_deer", deer(), .075, "spots", .62),
    "q_doe": lambda: beast("q_doe", quad("q", .74, .50, .150, .165, (.33, .20, .100, .060), (.19, .066, .032, .08), .034, (.20, .028, .9), (.085, .075, .030), E_(), C, .0100, 2.0), .075, "patches", .8),
    "q_ante": lambda: beast("q_ante", quad("q", .72, .46, .135, .155, (.36, .16, .088, .056), (.18, .060, .030, .09), .029, (.17, .022, 1.1), (.075, .060, .026), E_(), C, .0095, 2.0, extra=horns((.03, .06, .01, .016), (.05, .26, .07, .014), (.10, .44, .10, .010), (.09, .60, .16, .004))), .075, "saddle", .8),
    "q_ox": lambda: beast("q_ox", quad("q", .98, .86, .330, .385, (.24, .42, .220, .140), (.38, .130, .082, .20), .072, (.72, .030, 1.4), (.15, .01, .038), E_(.15), C, .0190, 1.1, hump=.12, extra=horns((.10, .08, .0, .050), (.30, .10, .02, .040), (.40, .28, .02, .026), (.32, .42, .04, .008))), .10, "saddle", 1.4),
    "q_goat": lambda: beast("q_goat", quad("q", .56, .44, .150, .175, (.24, .20, .110, .066), (.20, .068, .036, .09), .036, (.10, .020, .3), (.075, .010, .024), E_(), C, .0100, 2.2, extra=horns((.035, .06, .0, .030), (.060, .20, .07, .027), (.100, .26, .20, .020), (.130, .18, .30, .008))), .055, "saddle", .7),
    "q_bear": lambda: beast("q_bear", quad("q", .50, .52, .230, .250, (.10, .24, .170, .140), (.26, .135, .060, .07), .080, (.07, .035, .5), (.045, .055, .046), E_(.10), C, .0150, 2.4, hump=.03, toe=.09), .050, "none"),
    "q_rhino": lambda: beast("q_rhino", quad("q", .82, .98, .480, .500, (.05, .46, .330, .220), (.52, .190, .120, .16), .150, (.55, .035, 1.35), (.06, .12, .055), E_(.09), C, .0290, .8, more=[("head", (0, 1.34, 1.66), (0, 1.56, 1.72), .085, .020)], toe=.03), .08, "bands", 2.),
    "q_long": lambda: beast("q_long", quad("q", .11, .20, .050, .052, (.030, .070, .042, .034), (.080, .037, .017, .020), .0135, (.33, .021, .25), (.012, .006, .013), E_(.15), C, .0040, 6., toe=.02), .010, "bands", .16),
    "q_hare": lambda: beast("q_hare", quad("q", .16, .13, .062, .055, (.055, .055, .040, .037), (.062, .040, .024, .022), .0135, (.045, .021, -.5), (.012, .115, .017), E_(.20), C, .0040, 6., toe=.03), .012, "none"),
    "q_squir": lambda: beast("q_squir", quad("q", .055, .060, .027, .026, (.018, .022, .020, .018), (.034, .0195, .010, .010), .0065, (.17, .017, -.45), (.004, .013, .007), E_(.20), C, .0021, 11., toe=.012), .006, "bands", .055),
    "q_hog": lambda: beast("q_hog", pig(), .035, "none", .5, .08),
    "q_ape": lambda: beast("q_ape", quad("q", .36, .21, .078, .086, (.13, .06, .050, .047), (.048, .064, .034, .018), .021, (.78, .013, -.55), (.024, .008, .015), (.13, (.30, .17, .06)), C, .0058, 3.0, toe=.035), .028, "none", .5, .45),
    "q_big": lambda: beast("q_big", quad("q", .56, .64, .160, .180, (.17, .26, .130, .100), (.165, .110, .057, .04), .050, (.92, .030, .7), (.036, .046, .032), (.14, (.70, .60, .20)), C, .0115, 1.9, toe=.05), .010, "spots", 1.0),
}
if __name__ == "__main__":
    for n in B:
        if not names or n in names: B[n]().build()
