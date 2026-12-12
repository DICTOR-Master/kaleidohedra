# The Dancing Sun EXACTLY in Q(sqrt2, sqrt3, sqrt5) (12 Dec 2026; python-flint, q235.py): corners (polar of the 90-corner
# Dancing Star, scaled to hold OG), volume, the Frustrua OG ⊂ DS and DS ⊂ rTI with their contacts, and the controls. Every
# equality is exact (coefficients), every comparison an Arb ball with a proved error bound. Replaces the 70-digit
# identifications of ds_exact.py. With Claude (Anthropic).
import json, os, sys, itertools, numpy as np, sympy as sp
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from q235 import Q235, from_sympy
ST = '~/k-research/studies/'
Z = Q235(0)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def fl(p): return np.array([float(x) for x in p])
def build_DS():
    r5, r3 = sp.sqrt(5), sp.sqrt(3); phi = (1 + r5) / 2; q = 1 / phi
    V = [sp.Matrix([x, y, z]) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    for a in (1, -1):
        for b in (1, -1):
            V += [sp.Matrix([0, a * q, b * phi]), sp.Matrix([a * q, b * phi, 0]), sp.Matrix([a * phi, 0, b * q])]
    n = sp.Matrix([1, 1, 1]) / r3
    H = [v - (r3 / 3) * n for v in V if sp.simplify(v.dot(n) - r3 / 3) == 0]; assert len(H) == 6
    c = sp.sqrt(6) * (r5 + 1) / 8; s = sp.sqrt(3) * (r5 - 2) / 3 * c
    K = sp.Matrix([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]])
    Rt = sp.eye(3) + s * K + (1 - c) * K * K
    Hr = [tuple(from_sympy(x) for x in (Rt * h)) for h in H]
    def rotn(ax, t):
        ax = np.array(ax, float); ax /= np.linalg.norm(ax)
        Kk = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + np.sin(t) * Kk + (1 - np.cos(t)) * Kk @ Kk
    pf = (1 + 5 ** .5) / 2
    G = [np.eye(3)]; gens = [rotn((0, pf, 1), 2 * np.pi / 5), rotn((1, 1, 1), 2 * np.pi / 3)]
    while True:
        add = [x for x in [a @ b for a in G for b in gens] if not any(np.allclose(x, y) for y in G)]
        if not add: break
        for x in add:
            if not any(np.allclose(x, y) for y in G): G.append(x)
    half = Q235(Fr(1, 2)); r5q = from_sympy(sp.sqrt(5)); ph = (Q235(1) + r5q) * half
    cand = {0: Z, 1: Q235(1), -1: Q235(-1), .5: half, -.5: -half, pf / 2: ph * half, -pf / 2: -(ph * half),
            1 / (2 * pf): half / ph, -1 / (2 * pf): -(half / ph)}
    def snap(x):
        for k, v in cand.items():
            if abs(x - k) < 1e-9: return v
        raise ValueError(x)
    GE = [[[snap(g[i, j]) for j in range(3)] for i in range(3)] for g in G]
    U = []
    for g in GE:
        for hpt in Hr:
            e = tuple(dot(g[i], hpt) for i in range(3))
            if not any(dot(sub(e, u), sub(e, u)).is_zero() for u in U): U.append(e)
    assert len(U) == 90
    hU = ConvexHull(np.array([fl(u) for u in U])); faces = {}
    for eq, simp in zip(hU.equations, hU.simplices): faces.setdefault(tuple(np.round(eq, 7)), set()).update(simp)
    assert len(faces) == 92
    poles = []
    for vs in faces.values():
        a, b, cc = [U[i] for i in list(vs)[:3]]
        nn = cross(sub(b, a), sub(cc, a)); d = dot(nn, a)
        assert all(dot(nn, U[i]) == d for i in vs), 'face not planar (exact)'
        assert all(dot(nn, u) <= d for u in U) or all(dot(nn, u) >= d for u in U), 'not a facet (exact)'
        if d < Z: nn = tuple(-x for x in nn); d = -d
        poles.append(tuple(x / d for x in nn))
    return U, poles
def load_Q5(name):
    raw = json.load(open(ST + '2026-10-25-gnomon-shapes/stations-exact.json'))[name]
    return [tuple(Q235(Fr(a)) + Q235(Fr(b)) * from_sympy(sp.sqrt(5)) for a, b in p) for p in raw]
def faces_of(P):
    Pf = np.array([fl(p) for p in P]); h = ConvexHull(Pf); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    out = []
    for vs in F.values():
        vs = list(vs); a, b, c = [P[i] for i in vs[:3]]
        n = cross(sub(b, a), sub(c, a)); d = dot(n, a)
        if d < Z: n = tuple(-x for x in n); d = -d
        assert all(dot(n, P[i]) == d for i in vs) and all(dot(n, p) <= d for p in P), 'facet not exact'
        Pc = Pf[vs].mean(0); nf = fl(n); u = Pf[vs[0]] - Pc; w = np.cross(nf, u)
        vs.sort(key=lambda i: np.arctan2((Pf[i] - Pc) @ w, (Pf[i] - Pc) @ u))
        out.append((n, d, vs))
    return out
def volume(P, F):
    V = Z
    for n, d, vs in F:
        for i in range(1, len(vs) - 1):
            a, b, c = P[vs[0]], P[vs[i]], P[vs[i + 1]]
            V = V + dot(a, cross(b, c)) * Q235(Fr(1, 6))
    return V
def contact(Pin, Pout, Fout, Fin):
    on = [set(j for j, (n, d, _) in enumerate(Fout) if dot(n, p) == d) for p in Pin]
    inside = all(dot(n, p) <= d for p in Pin for n, d, _ in Fout)
    E = set()
    for n, d, vs in Fin:
        for a, b in zip(vs, vs[1:] + vs[:1]): E.add(tuple(sorted((a, b))))
    Vc = [i for i in range(len(Pin)) if on[i]]; Ec = [e for e in E if on[e[0]] & on[e[1]]]
    Fc = [k for k, (n, d, vs) in enumerate(Fin) if set.intersection(*[on[i] for i in vs])]
    par = {v: v for v in Vc}
    def f(v):
        while par[v] != v: v = par[v]
        return v
    for a, b in Ec: par[f(a)] = f(b)
    C = len({f(v) for v in Vc}) if Vc else 0
    parts = len(Ec) - len(Vc) + C + 1 - len(Fc) if Vc else 1
    return dict(inside=inside, corners=len(Vc), faces_touched=len(set().union(*on)) if Vc else 0, edges=len(Ec), cfaces=len(Fc), parts=parts)
def exact_DS():
    U, poles = build_DS()
    OG = load_Q5('OG')
    smin = None
    for o in OG:
        for u in U:
            v = dot(o, u)
            if smin is None or v > smin: smin = v
    return [tuple(smin * x for x in p) for p in poles], smin
if __name__ == '__main__':
    OK = []
    DS, smin = exact_DS(); print('DS corners', len(DS), ' scale', smin)
    FD = faces_of(DS); VD = volume(DS, FD)
    r5 = from_sympy(sp.sqrt(5))
    target = (Q235(45) + Q235(15) * r5) * Q235(Fr(1, 8))
    ok = VD == target; OK.append(ok); print('vol DS =', VD, '; equals (45 + 15√5)/8 exactly:', ok)
    PO, PR = load_Q5('OG'), load_Q5('rTI'); FO, FR = faces_of(PO), faces_of(PR)
    VO, VR = volume(PO, FO), volume(PR, FR)
    pub = Q235(Fr(-5395, 456)) + Q235(Fr(1633, 228)) * r5
    ok = (VR - VO) == pub; OK.append(ok); print('control: vol rTI - vol OG = published O ⊂ rTI Frustruus exactly:', ok)
    want = {('OG', 'DS'): (Q235(295) - Q235(20) * r5) * Q235(Fr(1, 228)), ('DS', 'rTI'): (Q235(-105) + Q235(58) * r5) * Q235(Fr(1, 8))}
    for A, PA, FA, B, PB, FB, VA, VB in (('OG', PO, FO, 'DS', DS, FD, VO, VD), ('DS', DS, FD, 'rTI', PR, FR, VD, VR)):
        c = contact(PA, PB, FB, FA); V = VB - VA; ok = c['inside'] and V == want[(A, B)]; OK.append(ok)
        print(f"{A} ⊂ {B}: Frustruus {V} (= the 70-digit closed form exactly: {V == want[(A, B)]}); inside {c['inside']};"
              f" {c['corners']} corners of {A} on {c['faces_touched']} faces of {B}, {c['edges']} contact edges,"
              f" {c['cfaces']} contact faces; parts {c['parts']}")
    print('FINAL ok' if all(OK) else 'FINAL FAIL')
