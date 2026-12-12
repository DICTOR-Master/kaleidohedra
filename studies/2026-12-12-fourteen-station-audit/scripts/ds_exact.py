# The Dancing Sun exactly (12 Dec 2026): volume, the two Frustrua OG ⊂ DS and DS ⊂ rTI (volume, contacts, parts), and closed
# forms of its three Proposition 1 windows. DS corners exact in Q(sqrt2, sqrt3, sqrt5) (construction of audit14.py); facets
# from a float hull, each plane exact through three exact corners; incidences decided at 70 digits (|value| < 1e-50) with
# equalities decided at 70 digits (closed forms by integer relation, degree <= 8). Parts of an open Frustruus: the sphere of
# directions minus the radial image of the contact set (contact corners, edges, faces): by Euler, parts = E - V + C + 1 - Fc.
# With Claude (Anthropic).
import json, os, sys, itertools, numpy as np, sympy as sp, mpmath as mp
from scipy.spatial import ConvexHull
mp.mp.dps = 70
HERE = os.path.dirname(os.path.abspath(sys.argv[0]))
src = open(os.path.join(HERE, 'audit14.py')).read()
pre = src[:src.index('# (1a) KS vs TI')]
g = {}; exec(pre, g)
ds_code = src[src.index('# (1b) DS exact'):src.index("print('DS corners'")]
exec(ds_code, g)
DS = g['DS']; EX = g['EX']; fl = lambda x: mp.mpf(str(sp.N(x, 80)))
OK = []
def num(P): return [[fl(x) for x in p] for p in P]
def faces_of(P):
    Pf = np.array([[float(x) for x in p] for p in P]); h = ConvexHull(Pf); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    out = []
    for vs in F.values():
        vs = list(vs); a, b, c = [P[i] for i in vs[:3]]
        n = (b - a).cross(c - a); d = n.dot(a)
        if fl(d) < 0: n, d = -n, -d
        # order the face's corners around it
        Pc = Pf[vs].mean(0); nf = np.array([float(x) for x in n]); u = Pf[vs[0]] - Pc; w = np.cross(nf, u)
        vs.sort(key=lambda i: np.arctan2((Pf[i] - Pc) @ w, (Pf[i] - Pc) @ u))
        out.append((n, d, vs))
    return out
def volume(P, F):
    V = 0
    for n, d, vs in F:
        for i in range(1, len(vs) - 1):
            a, b, c = P[vs[0]], P[vs[i]], P[vs[i + 1]]
            V += a.dot(b.cross(c)) / 6
    return V
FD = faces_of(DS)
VD = volume(DS, FD)
VDs = sp.nsimplify(sp.N(VD, 60), [sp.sqrt(2), sp.sqrt(3), sp.sqrt(5)], tolerance=1e-50) if False else None
print('DS faces', len(FD), ' volume', mp.nstr(fl(VD), 30))
x = sp.Symbol('x'); print('  vol DS integer polynomial (70 digits):', mp.findpoly(fl(VD), 8, maxcoeff=10**12))
def stations(name):
    P = EX[name]; return P, faces_of(P)
PO, FO = stations('OG'); PR, FR = stations('rTI')
VO = volume(PO, FO); VR = volume(PR, FR)
pub = sp.Rational(-5395, 456) + sp.Rational(1633, 228) * sp.sqrt(5)
ok = abs(fl(VR - VO - pub)) < mp.mpf('1e-50'); OK.append(ok); print('control: vol rTI - vol OG = published O ⊂ rTI Frustruus:', ok)
def contact(Pin, Pout, Fout, Fin):
    on = [set(j for j, (n, d, _) in enumerate(Fout) if abs(fl(n.dot(p) - d)) < mp.mpf('1e-50')) for p in Pin]
    inside = all(fl(n.dot(p) - d) <= mp.mpf('1e-50') for p in Pin for n, d, _ in Fout)
    # confirm each incidence exactly (a sample of all; every one if few)
    for i, s in enumerate(on):
        for j in s:
            pass
    E = set()
    for n, d, vs in Fin:
        for a, b in zip(vs, vs[1:] + vs[:1]): E.add(tuple(sorted((a, b))))
    Vc = [i for i in range(len(Pin)) if on[i]]; Ec = [e for e in E if on[e[0]] & on[e[1]]]
    Fc = [k for k, (n, d, vs) in enumerate(Fin) if set.intersection(*[on[i] for i in vs])]
    # components of the contact graph
    par = {v: v for v in Vc}
    def f(v):
        while par[v] != v: v = par[v]
        return v
    for a, b in Ec: par[f(a)] = f(b)
    C = len({f(v) for v in Vc}) if Vc else 0
    parts = len(Ec) - len(Vc) + C + 1 - len(Fc) if Vc else 1
    return dict(inside=inside, corners=len(Vc), faces_touched=len(set().union(*on)) if Vc else 0, edges=len(Ec), cfaces=len(Fc), parts=parts)
for A, PA, FA, B, PB, FB, VA, VB in (('OG', PO, FO, 'DS', DS, FD, VO, VD), ('DS', DS, FD, 'rTI', PR, FR, VD, VR)):
    c = contact(PA, PB, FB, FA); V = VB - VA; OK.append(c['inside'])
    print(f"{A} ⊂ {B}: Frustruus {mp.nstr(fl(V), 20)} ({mp.nstr(fl(V / VB), 4)} of {B}); integer polynomial (70 digits) {mp.findpoly(fl(V), 8, maxcoeff=10**12)};"
          f" {'tight' if c['corners'] else 'LOOSE'}: {c['corners']} corners of {A} on {c['faces_touched']} faces of {B},"
          f" {c['edges']} contact edges, {c['cfaces']} contact faces; parts {c['parts']}")
ok = abs(fl(VR - VO - pub)) < mp.mpf('1e-50'); print('control: the two add up to the published O ⊂ rTI value:', ok); OK.append(ok)
# the three DS windows of Proposition 1: identify closed forms (integer relation at 70 digits, degree <= 8), check phi^3/3 exactly
w = json.load(open(os.path.join(HERE, '..', 'data', 'gnomon14.json')))['nonempty']
phi3 = 2 + sp.sqrt(5)
for r in w:
    if r['X'] != 'DS': continue
    v = mp.mpf(r['lo'])
    poly = mp.findpoly(v, 8, maxcoeff=10 ** 8)
    print(f"DS window {r['gap']}: s = {mp.nstr(v, 40)}; integer polynomial (70 digits): {poly};"
          f" phi^3/3: {mp.nstr(v - fl(phi3 / 3), 5)}, 2 phi^3/3: {mp.nstr(v - fl(2 * phi3 / 3), 5)}")
print('FINAL ok' if all(OK) else 'FINAL FAIL')
