"""Seven more vehicles of our own design: electric rickshaw, traveller van, concrete mixer, water tanker, school bus, double-decker and a low supercar.
usage: python build_fleet_more.py <out dir> [names...]"""
import sys
import build_vehicles as B
from build_vehicles import *
from build_fleet import reshape, bar, stripe, plates, van_body, sidewin, lights, six, W, K, GR
def erick():      # the electric rickshaw: a flat nose, a roof on thin posts, two benches face to face
    v = Veh("erick"); r = .24
    v.prism([(-1.42, .46), (-.95, .34), (-.88, .98), (-1.02, 1.16), (-1.30, 1.08), (-1.44, .80)], .78, "paint", W, bevel=.07, seg=3); v.prism([(-1.02, .36), (-.80, .36), (-.80, .98), (-.94, 1.10)], 1.02, "paint", W, bevel=.04)
    v.box((0, .20, .36), (1.02, 2.3, .10), "paint", W, .03); v.box((0, .20, .415), (.96, 2.1, .02), "matte", (.16, .16, .17), .004)
    for s in (-1, 1): v.box((s * .50, .62, .58), (.05, 1.45, .36), "paint", W, .015); v.box((s * .53, .62, .66), (.012, 1.35, .10), "matte", (.93, .80, .12), .003); v.box((s * .53, .62, .50), (.012, 1.35, .05), "matte", (.05, .35, .16), .003)
    v.box((0, 1.33, .72), (1.04, .05, .64), "paint", W, .02)
    for y, b in ((.18, 1), (1.12, -1)): v.box((0, y, .62), (.92, .38, .10), "cloth", (.42, .06, .08), .04, seg=3); v.box((0, y + .20 * (1 if b < 0 else -1), .86), (.92, .07, .38), "cloth", (.42, .06, .08), .03, seg=3); v.box((0, y, .48), (.86, .34, .18), "matte", (.20, .20, .21), .01)
    v.box((0, -.42, .58), (.62, .36, .12), "cloth", (.06, .06, .07), .04, seg=3); v.box((0, -.42, .46), (.56, .32, .14), "matte", (.20, .20, .21), .01)
    for s in (-1, 1):
        v.rod((s * .46, -.88, 1.02), (s * .50, -.74, 1.72), .018, "metal", CH); [v.rod((s * .51, y, .76), (s * .51, y, 1.74), .016, "metal", CH) for y in (-.06, .62, 1.30)]; v.rod((s * .52, -.06, 1.02), (s * .52, 1.30, 1.02), .012, "metal", CH, 6)
        v.cyl((s * .30, -1.37, .96), .07, .05, "Y", "lamp", (1, .96, .86), 16); v.box((s * .44, 1.365, .62), (.10, .03, .13), "tail", (.75, .02, .02), .01); v.rod((s * .36, -.92, 1.16), (s * .58, -.98, 1.32), .009, "metal", CH, 6); v.box((s * .62, -.98, 1.34), (.12, .03, .08), "trim", K, .01)
    v.prism([(-.96, 1.70), (1.44, 1.72), (1.42, 1.80), (.3, 1.85), (-.90, 1.80)], 1.12, "paint", W, bevel=.03, seg=2); v.box((0, .22, 1.70), (1.14, 2.38, .03), "matte", (.93, .80, .12), .01)
    v.quad([(-.44, -.90, 1.12), (.44, -.90, 1.12), (.47, -.76, 1.68), (-.47, -.76, 1.68)], "glass", GL); v.rod((-.30, -.86, 1.14), (.30, -.86, 1.14), .014, "metal", CH); [v.rod((s * .30, -.86, 1.14), (s * .36, -.74, 1.15), .018, "trim", K) for s in (-1, 1)]
    for i in range(7): v.box((-.48 + i * .16, 1.455, 1.66), (.03, .01, .10), "matte", ((.85, .08, .10), (.95, .72, .05), (.05, .45, .20))[i % 3], .002)      # paper strips at the back
    plates(v, -1.47, .40, 1.36, .42, .15); v.wheel("wheel_f", (0, -1.15, r), r, .10, (.55, .56, .58), 8); v.wheel("wheel_rl", (-.44, .92, r), r, .11, (.55, .56, .58)); v.wheel("wheel_rr", (.44, .92, r), r, .11, (.55, .56, .58)); v.save()
def traveller():      # twelve seats, a short nose and a high roof
    v = Veh("traveller"); w = 1.86; ax = (-1.78, 1.58); r = .34; cw = [cutter((x, y, r), r * 1.20, .62) for x in (-.93, .93) for y in ax]
    v.prism([(-2.62, .34), (2.72, .34), (2.74, 1.2), (2.70, 2.36), (2.56, 2.48), (-1.05, 2.50), (-1.36, 2.42), (-1.56, 2.26), (-2.08, 1.34), (-2.24, 1.22), (-2.58, 1.10), (-2.70, .96), (-2.73, .60)], w, "paint", W, wtop=1.70, bevel=.09, seg=4, cut=cw)
    arches(v, ax, w / 2 - .03, r * 1.20)
    v.quad([(-.78, -2.085, 1.38), (.78, -2.085, 1.38), (.73, -1.61, 2.24), (-.73, -1.61, 2.24)], "glass", GL); sidewin(v, w, -1.78, -.72, 1.34, 2.10, .945)
    for i in range(3): sidewin_(v, w, -.58 + i * 1.08, .42 + i * 1.08, 1.34, 2.10)
    v.quad([(.74, 2.735, 1.38), (-.74, 2.735, 1.38), (-.72, 2.735, 2.10), (.72, 2.735, 2.10)], "glass", GL)
    for s in (-1, 1): v.box((s * .66, -2.66, .94), (.34, .10, .20), "lamp", (1, .96, .86), .04); v.box((s * .82, 2.72, 1.05), (.12, .04, .40), "tail", (.75, .02, .02), .01); v.box((s * 1.05, -1.74, 1.56), (.20, .07, .28), "matte", K, .03); stripe(v, .935, -1.9, 2.65, 1.10, .10, (.55, .56, .58))
    v.box((0, -2.74, .92), (.90, .05, .20), "trim", K, .02); [v.box((0, -2.765, .85 + i * .055), (.86, .012, .018), "metal", CH, .004) for i in range(3)]; v.box((0, -2.74, .50), (1.84, .14, .22), "matte", K, .05); v.box((0, 2.74, .50), (1.84, .10, .20), "matte", K, .04)
    for s in (-1, 1): v.rod((s * .66, -.8, 2.60), (s * .66, 2.3, 2.60), .018, "metal", CH); [v.rod((s * .66, y, 2.47), (s * .66, y, 2.60), .014, "metal", CH, 6) for y in (-.7, .3, 1.3, 2.2)]
    [v.rod((-.66, y, 2.60), (.66, y, 2.60), .014, "metal", CH, 6) for y in (-.7, .3, 1.3, 2.2)]; v.box((.3, .9, 2.68), (.60, .80, .16), "matte", (.20, .26, .34), .05); v.box((-.34, 1.6, 2.70), (.46, .56, .20), "matte", (.38, .22, .14), .05)
    plates(v, -2.815, .44, 2.80, .46); six(v, .79, ax, .34, .20); v.save()
def sidewin_(v, w, y0, y1, z0, z1, k=.945):
    h = (z1 - .40) / 2.08; o0 = w / 2 - (w - 1.70) / 2 * (z0 - .40) / 2.08 + .006; o1 = w / 2 - (w - 1.70) / 2 * h + .006
    for s in (-1, 1): p = [(s * o0, y0, z0), (s * o0, y1, z0), (s * o1, y1, z1), (s * o1, y0, z1)]; v.quad(p if s > 0 else p[::-1], "glass", GL)
def cab(v, col, y0=-3.45, w=2.30, top=2.62):      # a cab over the engine, square and honest
    d = y0 + 1.75; v.prism([(y0, .62), (d, .62), (d, top), (y0 + .36, top), (y0 + .14, top - .24), (y0 - .02, 1.50)], w, "paint", col, wtop=w - .12, bevel=.06, seg=3)
    v.quad([(-w * .43, y0 - .045, 1.58), (w * .43, y0 - .045, 1.58), (w * .41, y0 + .095, top - .28), (-w * .41, y0 + .095, top - .28)], "glass", GL); v.box((0, y0 - .03, 1.20), (w * .72, .05, .34), "trim", K, .02); [v.box((0, y0 - .06, 1.08 + i * .08), (w * .68, .015, .025), "metal", CH, .004) for i in range(4)]
    for s in (-1, 1):
        q = [(s * (w / 2 - .035), y0 + .28, 1.56), (s * (w / 2 - .035), d - .30, 1.56), (s * (w / 2 - .05), d - .30, top - .28), (s * (w / 2 - .05), y0 + .42, top - .28)]; v.quad(q if s > 0 else q[::-1], "glass", GL)
        v.box((s * (w / 2 + .13), y0 + .10, 1.86), (.14, .06, .40), "matte", K, .02); v.rod((s * (w / 2 - .04), y0 + .16, 2.05), (s * (w / 2 + .13), y0 + .10, 2.02), .014, "matte", K, 6); v.box((s * w * .38, y0 - .07, .84), (.32, .06, .18), "lamp", (1, .96, .86), .03); v.box((s * w * .49, d - .6, .74), (.10, .5, .06), "metal", GR, .01)
    v.box((0, y0 - .06, .62), (w, .16, .26), "matte", K, .05); v.box((0, y0 + .30, top + .05), (w * .80, .22, .10), "matte", K, .03); [v.box((x, y0 + .17, top + .06), (.12, .03, .07), "lamp", (1, .72, .2), .01) for x in (-.7, 0, .7)]
def back(v, y, w=2.30):
    for s in (-1, 1): v.box((s * w * .42, y, .86), (.28, .04, .14), "tail", (.75, .02, .02), .01); v.box((s * w * .30, y - .05, .50), (.40, .02, .36), "matte", K, .005)
    v.box((0, y - .01, .62), (w * .96, .08, .10), "matte", (.90, .72, .05), .02)
def mixer():
    v = Veh("mixer"); cab(v, W); v.box((0, .85, .82), (1.0, 5.2, .22), "matte", K, .02); Dr = (.92, .90, .84)
    R = [(-1.35, .55), (-1.15, .86), (-.30, 1.18), (.75, 1.22), (1.60, .98), (2.45, .62), (2.75, .55)]; t = math.radians(13)
    def P(y, rr, a): z = math.cos(a) * rr; return ((math.sin(a) * rr), y * math.cos(t) - z * math.sin(t) + .35, 2.10 + y * math.sin(t) + z * math.cos(t))
    bm = bmesh.new(); n = 30; rings = [[bm.verts.new(P(y, rr, 2 * math.pi * i / n)) for i in range(n)] for y, rr in R]
    for a, b in zip(rings, rings[1:]): [bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])) for i in range(n)]
    bm.faces.new(rings[0]); bm.faces.new(rings[-1][::-1]); v.nodes["drum"] = Vector(P(0, 0, 0)); v.mesh(bm, "matte", Dr, node="drum", angle=50)
    for h in range(3):      # the painted spiral
        for i in range(26):
            u = i / 26; y = -1.1 + u * 3.5; rr = np.interp(y, [q[0] for q in R], [q[1] for q in R]) + .012; a = h * 2.0944 + u * 4.6; y2 = y + 3.5 / 26; r2 = np.interp(y2, [q[0] for q in R], [q[1] for q in R]) + .012; a2 = a + 4.6 / 26; c = ((.84, .30, .04), (.05, .28, .45), (.84, .30, .04))[h]
            v.quad([P(y, rr, a), P(y2, r2, a2), P(y2 + .05, r2, a2 + .20), P(y + .05, rr, a + .20)], "matte", c, node="drum")
    for s in (-1, 1): v.rod((s * .7, 2.7, .95), (s * .45, 2.9, 2.35), .05, "metal", GR); v.rod((s * .7, -1.1, .95), (s * .4, -1.1, 1.75), .06, "metal", GR); v.box((s * 1.02, .9, .62), (.10, 2.6, .46), "matte", (.25, .25, .27), .03)
    v.prism([(2.95, 2.95), (3.55, 3.25), (3.40, 2.62), (3.05, 2.45)], .95, "metal", GR, bevel=.02); v.prism([(3.0, 2.35), (3.95, 1.35), (4.00, 1.45), (3.08, 2.48)], .50, "metal", GR, bevel=.02); v.cyl((.75, -1.25, 1.55), .30, .9, "X", "matte", (.80, .82, .84), 18, bevel=.03)
    for i in range(6): v.rod((-.95, 3.15, 1.0 + i * .28), (-.55, 3.15, 1.0 + i * .28), .015, "metal", CH, 6)
    back(v, 3.42); plates(v, -3.60, .58, 3.46, .44)
    six(v, .95, (-2.65, 1.55), .50, .26, (.70, .70, .72)); v.wheel("wheel_ml", (-.95, 2.62, .50), .50, .35, (.70, .70, .72)); v.wheel("wheel_mr", (.95, 2.62, .50), .50, .35, (.70, .70, .72)); v.save()
def tanker():      # drinking water for the streets where the tap is dry
    v = Veh("tanker"); cab(v, W); v.box((0, .85, .82), (1.0, 5.2, .22), "matte", K, .02); T = (.10, .34, .62); n = 32
    bm = bmesh.new(); prof = [(-1.45, .0), (-1.45, .80), (-1.38, .92), (-1.25, .97), (3.05, .97), (3.18, .92), (3.25, .80), (3.25, .0)]; rings = []
    for y, k in prof[1:-1]: rings.append([bm.verts.new((math.copysign(abs(math.sin(a)) ** .72, math.sin(a)) * 1.16 * k, y, 1.88 + math.copysign(abs(math.cos(a)) ** .80, math.cos(a)) * .92 * k)) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)])
    for a, b in zip(rings, rings[1:]): [bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])) for i in range(n)]
    bm.faces.new(rings[0]); bm.faces.new(rings[-1][::-1]); v.mesh(bm, "metal", T, angle=45)
    for y in (-.5, .9, 2.3): bm = bmesh.new(); A = np.linspace(0, 2 * math.pi, n, endpoint=False); q = [[bm.verts.new((math.copysign(abs(math.sin(a)) ** .72, math.sin(a)) * 1.145, y + d, 1.88 + math.copysign(abs(math.cos(a)) ** .80, math.cos(a)) * .91)) for a in A] for d in (-.04, .04)]; [bm.faces.new((q[0][i], q[0][(i + 1) % n], q[1][(i + 1) % n], q[1][i])) for i in range(n)]; v.mesh(bm, "metal", (.80, .82, .84), angle=45)
    for s in (-1, 1): v.box((s * 1.135, .90, 1.90), (.02, 2.2, .42), "matte", (.94, .94, .92), .005); [v.box((s * 1.15, .05 + i * .28, 1.90), (.01, .16, .22 - .05 * (i % 2)), "matte", T, .003) for i in range(7)]; v.cyl((s * .96, 2.9, .78), .055, .5, "Y", "matte", (.15, .35, .20), 10); v.rod((s * .40, -1.2, 2.86), (s * .40, 3.0, 2.86), .016, "metal", CH, 6)
    for y in (0, 1.8): v.cyl((0, y, 2.84), .26, .12, "Z", "metal", GR, 20, bevel=.02); v.rod((-.22, y, 2.93), (.22, y, 2.93), .016, "metal", CH, 6)
    v.cyl((0, 3.34, 1.18), .09, .22, "Y", "metal", (.72, .52, .15), 14); v.cyl((0, 3.44, 1.18), .13, .03, "Y", "matte", (.75, .05, .05), 14); [v.rod((-.75, 3.30, 1.05 + i * .30), (-.38, 3.30, 1.05 + i * .30), .015, "metal", CH, 6) for i in range(6)]
    back(v, 3.42); plates(v, -3.60, .58, 3.46, .44); six(v, .95, (-2.65, 2.05), .50, .26, (.70, .70, .72)); v.save()
def schoolbus():
    Y = (.95, .60, .02)
    def e(v):
        for ms in v.parts.values():
            for m, l in ms.items():
                if m == "paint": ms[m] = [(a, b, c, np.where(np.abs(d[:, :1] - .70) < .02, np.array([[*Y, 1.]]), np.array([[.97, .74, .20, 1.]]))) for a, b, c, d in l]
        for s in (-1, 1): v.box((s * 1.262, 0, 1.24), (.012, 7.4, .12), "matte", K, .003); v.box((s * 1.262, 0, .74), (.012, 7.4, .05), "matte", K, .003); [v.cyl((s * x, -3.86, 2.60), .09, .04, "Y", "lamp", c, 16) for x, c in ((.95, (1, .16, .05)), (.72, (1, .62, .05)))]
        v.box((0, -3.87, 2.60), (1.10, .03, .22), "matte", K, .01); [v.box((-.42 + i * .12, -3.89, 2.60), (.07, .012, .12 - .02 * (i % 3)), "matte", Y, .002) for i in range(8)]; v.box((1.30, -2.5, 1.5), (.02, .34, .34), "matte", (.72, .03, .03), .004)
    reshape(B.bus, "schoolbus", lambda x, y, z, wheel=False: (x, y * .82, z), e)
def decker():      # the red one with two floors, as it runs along the sea in Mumbai
    Rd = (.70, .035, .03); L = 4.7
    def e(v):
        v.box((0, .1, 3.06), (2.48, 2 * L - .5, .44), "paint", Rd, .05, seg=3); v.box((0, .1, 3.30), (2.50, 2 * L - .46, .06), "paint", (.96, .83, .52), .02); v.box((0, .1, 4.20), (2.46, 2 * L - .56, .16), "paint", (.94, .93, .90), .07, seg=3); v.box((0, .1, 4.10), (2.30, 2 * L - .8, .02), "cloth", (.62, .58, .48), .004)
        v.box((0, .1, 2.90), (2.3, 2 * L - .8, .03), "cloth", (.16, .15, .14), .01)
        for s in (-1, 1):
            for y in np.linspace(-L + .40, L - .22, 9): v.box((s * 1.20, y, 3.72), (.07, .10, .80), "paint", Rd, .02)
            v.rod((s * 1.20, -L + .40, 3.52), (s * 1.20, L - .22, 3.52), .012, "metal", CH, 6); v.box((s * 1.255, .1, 3.08), (.012, 6.2, .30), "matte", (.95, .80, .18), .003); [v.box((s * 1.265, -2.6 + i * .62, 3.08), (.01, .36, .16 - .04 * (i % 3)), "matte", (.10, .16, .42), .002) for i in range(10)]
            for i in range(8): v.box((s * .72, -L + 1.15 + i * 1.06, 3.20), (.84, .42, .10), "cloth", (.10, .22, .38), .03); v.box((s * .72, -L + 1.34 + i * 1.06, 3.46), (.84, .07, .48), "cloth", (.10, .22, .38), .03)
        v.quad([(-1.16, -L + .36, 3.32), (1.16, -L + .36, 3.32), (1.14, -L + .42, 4.12), (-1.14, -L + .42, 4.12)], "glass", GL); v.quad([(1.16, L - .16, 3.32), (-1.16, L - .16, 3.32), (-1.14, L - .18, 4.12), (1.14, L - .18, 4.12)], "glass", GL)
        v.box((0, -L + .33, 3.40), (.06, .05, .80), "paint", Rd, .02); v.box((0, -L + .32, 3.08), (1.5, .03, .26), "matte", K, .01); [v.box((-.52 + i * .15, -L + .30, 3.08), (.09, .012, .15 - .03 * (i % 2)), "lamp", (1, .72, .2), .002) for i in range(8)]
    reshape(B.bus, "decker", None, e)
def hyper():      # low, wide, the engine behind the seats and a wing on two blades
    def f(x, y, z, wheel=False):
        if wheel: return (x * 1.045, y * 1.03, z)
        k = max(0, min(1, (z - .45) / .75)); return (x * (1.045 - .05 * k), y * 1.03 - .22 * k * max(0, 1 - abs(y) / 1.6), z * (1 - .085 * k))
    def e(v):
        for s in (-1, 1):
            v.prism([(1.95, .86), (2.14, .88), (2.22, 1.26), (2.06, 1.26)], .025, "trim", K, x=s * .62, bevel=.006); v.prism([(.42, .56), (.86, .60), (.84, .74), (.60, .75)], .04, "trim", (.02, .02, .022), x=s * .965, bevel=.008); v.box((s * .985, -.05, .17), (.06, 1.9, .06), "trim", K, .015)
            v.box((s * .84, 2.10, 1.29), (.02, .36, .13), "trim", K, .006)
        v.box((0, 2.12, 1.27), (1.70, .34, .030), "trim", K, .010, (.12, 0, 0), seg=2); [v.box((0, 1.02 + i * .17, .985 - i * .020), (.86, .10, .018), "trim", (.02, .02, .022), .005, (.18, 0, 0)) for i in range(5)]; [v.box((-.48 + i * .16, 2.23, .20), (.014, .22, .18), "trim", K, .003) for i in range(7)]
    reshape(B.sport, "hyper", f, e)
def shikara():      # the long wooden taxi of the Kashmir lakes, with a painted roof, curtains and cushions. Height 0 is the waterline
    v = Veh("shikara", ground=None, dust=.1); D = (.38, .21, .10); Y = (.96, .72, .08); Rr = (.66, .05, .07)
    st = [(-5.4, .05, .62, .95), (-4.6, .30, .22, .66), (-3.2, .62, -.06, .46), (-1.2, .84, -.16, .38), (1.0, .86, -.16, .38), (2.8, .66, -.08, .44), (4.0, .34, .16, .58), (4.7, .06, .44, .78)]
    hull(v, st, 9, "matte", [(0, (.20, .11, .05)), (.55, D), (.86, Y)], (.50, .31, .17), .04, .04)
    for x in (-1, 1):
        for y in (-1.55, -.35, .85, 1.95): v.rod((x * .70, y, .36), (x * .70, y, 1.72), .024, "matte", Y, 8); v.cyl((x * .70, y, 1.05), .042, .10, "Z", "matte", Rr, 8)
        v.box((x * .70, .2, .70), (.03, 3.5, .05), "matte", Y, .01); [v.rod((x * .70, y, .42), (x * .70, y, .70), .012, "matte", Rr, 6) for y in np.arange(-1.4, 1.95, .24)]
        for y in (-1.50, 1.90): v.box((x * .70, y, 1.28), (.05, .26, .84), "cloth", Rr, .03, seg=2)
        v.box((x * .74, .2, 1.68), (.02, 3.84, .14), "cloth", Rr, .004); [v.cyl((x * .745, -1.66 + i * .233, 1.60), .07, .02, "X", "cloth", (Y, Rr)[i % 2], 10) for i in range(17)]
    roof = [(.84, 1.70), (.62, 1.90), (.28, 2.00), (0, 2.03)]; bm = bmesh.new(); q = [(-x, z) for x, z in roof] + [(x, z) for x, z in roof[:-1][::-1]]; P = [[bm.verts.new((x, y, z - (.0 if 0 else .02) + dz)) for x, z in q] for y, dz in ((-1.95, .06), (-.8, 0), (1.2, 0), (2.25, .06))]
    for a, b in zip(P, P[1:]): [bm.faces.new((a[i], a[i + 1], b[i + 1], b[i])) for i in range(len(q) - 1)]
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=.03); v.mesh(bm, "paint", W, angle=50)
    for y in (-1.97, 2.27): v.box((0, y, 1.80), (1.50, .03, .22), "matte", Y, .01); [v.cyl((-.6 + i * .2, y - .02 * (1 if y < 0 else -1), 1.80), .05, .02, "Y", "matte", ((.10, .30, .50), Rr)[i % 2], 10) for i in range(7)]
    v.box((0, 1.35, .28), (1.18, .80, .20), "cloth", Rr, .07, seg=3); v.box((0, 1.82, .62), (1.16, .16, .58), "cloth", Rr, .07, (-.25, 0, 0), seg=3); v.box((0, .25, .18), (1.16, 1.5, .10), "cloth", (.82, .56, .10), .04, seg=2); v.box((0, -.95, .28), (1.10, .50, .18), "cloth", (.10, .26, .42), .06, seg=3)
    for x, c in ((-.36, Y), (.02, (.10, .34, .30)), (.38, Y)): v.box((x, 1.68, .66), (.30, .12, .28), "cloth", c, .05, (-.35, 0, .1), seg=2)
    v.box((0, -3.3, .44), (.84, .34, .04), "matte", D, .01); v.cyl((0, -2.4, .34), .14, .18, "Z", "metal", (.72, .50, .20), 14); [v.cyl((-.10 + .07 * i, -2.4 + .05 * (i % 2), .50), .055, .05, "Z", "cloth", ((.90, .16, .34), (.96, .92, .88), Y)[i % 3], 8) for i in range(4)]
    v.rod((.30, 3.3, .55), (1.05, 2.5, .02), .022, "matte", D, 8); v.prism([(2.23, .02), (2.40, -.24), (2.57, .02), (2.51, .15), (2.40, .08), (2.29, .15)], .03, "matte", Y, x=1.08, bevel=.005); v.box((0, 2.82, .50), (1.0, .34, .05), "matte", D, .01)
    v.save()
def lakehouse():      # a carved cedar house that lies on the lake for a hundred years
    v = Veh("lakehouse", ground=None, dust=.2); D = (.36, .19, .09); L = (.54, .32, .16); K2 = (.22, .11, .05); G = (.14, .26, .20)
    v.prism([(-11.6, .55), (-10.6, -.35), (10.6, -.35), (11.6, .55), (11.6, .78), (-11.6, .78)], 4.6, "matte", K2, bevel=.05); v.box((0, .4, .82), (4.7, 22.6, .08), "matte", L, .01)
    v.box((0, 1.1, 2.15), (4.1, 18.4, 2.6), "matte", D, .03); v.box((0, 1.1, 3.54), (4.7, 19.4, .14), "matte", K2, .03); v.prism([(-8.5, 3.60), (10.7, 3.60), (10.2, 3.95), (-8.0, 3.95)], 4.0, "matte", G, wtop=2.2, bevel=.04)
    for x in (-1, 1):
        for i in range(9):
            y = -7.1 + i * 2.05; v.box((x * 2.06, y, 2.20), (.05, 1.15, 1.25), "glass", GL, .005); v.box((x * 2.09, y, 2.20), (.06, .05, 1.25), "matte", L, .005); v.box((x * 2.09, y, 2.50), (.06, 1.15, .05), "matte", L, .005)
            for s in (-1, 1): v.box((x * 2.11, y + s * .62, 2.20), (.10, .10, 1.45), "matte", L, .02)
            v.box((x * 2.11, y, 2.92), (.12, 1.34, .12), "matte", L, .02); v.box((x * 2.11, y, 1.50), (.14, 1.34, .10), "matte", L, .02); v.box((x * 2.08, y, 1.16), (.05, 1.15, .46), "matte", L, .02); v.cyl((x * 2.115, y, 1.16), .17, .03, "X", "matte", K2, 8)
        for i in range(39): v.prism([(-.22, 0), (.22, 0), (.10, -.17), (0, -.25), (-.10, -.17)], .03, "matte", L, x=x * 2.33, bevel=.004) if 0 else v.box((x * 2.34, -8.35 + i * .497, 3.36), (.03, .36, .24 - .10 * (i % 2)), "matte", L, .01)
    for x in (-2.1, -.75, .75, 2.1): v.rod((x, -10.9, .82), (x, -10.9, 3.50), .07, "matte", L, 10); v.cyl((x, -10.9, 1.9), .11, .16, "Z", "matte", K2, 10); v.cyl((x, -10.9, 3.35), .12, .12, "Z", "matte", K2, 10)
    v.box((0, -9.6, 3.54), (4.7, 3.2, .14), "matte", K2, .03); v.prism([(-11.3, 3.60), (-7.8, 3.60), (-7.8, 3.92), (-10.7, 3.92)], 4.0, "matte", G, wtop=2.2, bevel=.04); v.box((0, -8.12, 1.85), (1.0, .06, 2.0), "matte", L, .02); v.box((0, -8.16, 1.9), (.7, .03, 1.5), "glass", GL, .005)
    for a, b in (((-2.1, -10.9), (-.75, -10.9)), ((.75, -10.9), (2.1, -10.9)), ((-2.2, -10.9), (-2.2, -8.1)), ((2.2, -10.9), (2.2, -8.1))):
        n = int(max(abs(a[0] - b[0]), abs(a[1] - b[1])) / .16); v.rod((*a, 1.62), (*b, 1.62), .045, "matte", L, 8); [v.rod((a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n, .84), (a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n, 1.60), .022, "matte", L, 6) for i in range(n + 1)]
    for i in range(3): v.box((0, -11.35 - i * .30, .70 - i * .24), (1.2, .30, .07), "matte", L, .01)
    for x in (-1, 1): v.box((x * 1.35, -9.3, 1.10), (.60, 1.7, .22), "cloth", (.66, .05, .07), .07, seg=3); v.box((x * 1.72, -9.3, 1.42), (.14, 1.7, .55), "cloth", (.66, .05, .07), .05, seg=3); v.cyl((x * 1.45, -10.7, 2.95), .10, .20, "Z", "lamp", (1, .78, .36), 10)
    v.box((0, -9.4, 1.18), (.6, .8, .06), "matte", K2, .02); v.rod((0, -9.4, .86), (0, -9.4, 1.16), .05, "matte", K2, 8); v.box((0, -11.05, 3.22), (2.3, .05, .36), "matte", (.92, .84, .62), .01); v.box((0, -11.09, 3.22), (1.9, .02, .12), "matte", (.50, .05, .06), .01)
    for x, y in ((-1.6, -11.2), (1.6, -11.2)): v.cyl((x, y, .98), .20, .30, "Z", "matte", (.62, .28, .16), 12); [v.cyl((x + math.cos(a) * .12, y + math.sin(a) * .12, 1.22 + .05 * (i % 2)), .08, .08, "Z", "cloth", ((.85, .08, .16), (.95, .55, .70))[i % 2], 7) for i, a in enumerate(np.arange(0, 6.2, 1.05))]
    v.save()
FLEET = [erick, traveller, mixer, tanker, schoolbus, decker, hyper, shikara, lakehouse]
if __name__ == "__main__":
    for f in FLEET:
        if len(sys.argv) < 3 or f.__name__ in sys.argv[2:]: f()
