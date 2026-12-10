# Exact pit pieces of the hull fill in Q(sqrt5) as pairs of fractions (DICTO 10 Dec 2026: "make the pit counts exact").
# Same method and checks as hullfill_exact.py (sympy), which was too slow for the dodecahedron (job hullfill-exact hit its cap):
# the plan's decided fallback. Float geometry finds combinatorics only; every pit corner is solved exactly as the meeting point
# of three exact planes (Cramer in Q(sqrt5)); volumes are exact sums of determinants. Checks, exact: body = 8/9 solid;
# body + pits = hull. Control: the icosahedron must reproduce the sympy result (pit 5/162 + sqrt5/54).
# With Claude (Anthropic).
import itertools, json, sys, numpy as np
from fractions import Fraction as F
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog

class Q5:
    __slots__ = ("a", "b")
    def __init__(s, a=0, b=0): s.a = F(a); s.b = F(b)
    @staticmethod
    def of(x): return x if isinstance(x, Q5) else Q5(x, 0)
    def __add__(s, o): o = Q5.of(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): o = Q5.of(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q5.of(o) - s
    def __mul__(s, o): o = Q5.of(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __truediv__(s, o):
        o = Q5.of(o); n = o.a * o.a - 5 * o.b * o.b
        if n == 0: raise ZeroDivisionError
        return s * Q5(o.a / n, -o.b / n)
    def __eq__(s, o): o = Q5.of(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 1 if (a > 0 or b > 0) else 0
        if a <= 0 and b <= 0: return -1
        d = a * a - 5 * b * b          # opposite signs: the larger in size decides
        return (1 if a > 0 else -1) if d > 0 else (1 if b > 0 else -1)
    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f"{s.b}*sqrt(5)"
        return f"{s.a} + {s.b}*sqrt(5)"

def add(u, v): return [x + y for x, y in zip(u, v)]
def sub(u, v): return [x - y for x, y in zip(u, v)]
def sc(c, u): return [c * x for x in u]
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
def det3(u, v, w): return dot(u, cross(v, w))
f = lambda u: np.array([float(x) for x in u])
P5 = Q5(F(1, 2), F(1, 2)); I5 = Q5(F(-1, 2), F(1, 2))   # phi, 1/phi

def solid(name):
    if name == "tetrahedron": V = [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]
    if name == "octahedron": V = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
    if name == "cube": V = list(itertools.product((-1,1), repeat=3))
    if name == "icosahedron":
        V = []
        for a in (1,-1):
            for b in (1,-1): V += [(0, a, b*P5), (a, b*P5, 0), (b*P5, 0, a)]
    if name == "dodecahedron":
        V = list(itertools.product((-1,1), repeat=3))
        for a in (1,-1):
            for b in (1,-1): V += [(0, a*I5, b*P5), (a*I5, b*P5, 0), (a*P5, 0, b*I5)]
    return [[Q5.of(x) for x in v] for v in V]

def facets(P):
    h = ConvexHull(P); Fc = {}
    for eq, s in zip(h.equations, h.simplices): Fc.setdefault(tuple(np.round(eq, 8)), set()).update(s)
    out = []
    for key, vs in Fc.items():
        n = np.array(key[:3]); vs = list(vs); c = P[vs].mean(0); u = P[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        vs.sort(key=lambda i: np.arctan2((P[i]-c) @ w, (P[i]-c) @ u)); out.append(vs)
    return out, h

def xvol(E, Fl):
    c = [sum((e[r] for e in E), Q5()) / len(E) for r in range(3)]
    v = Q5()
    for vs in Fl:
        for a, b in zip(vs[1:-1], vs[2:]):
            d = det3(sub(E[vs[0]], c), sub(E[a], c), sub(E[b], c))
            v = v + (d if d.sign() >= 0 else -d)
    return v / 6

def plane(p0, p1, p2):
    n = cross(sub(p1, p0), sub(p2, p0)); return n, dot(n, p0)

def solve3(pl):
    (n1, d1), (n2, d2), (n3, d3) = pl; D = det3(n1, n2, n3)
    num = add(add(sc(d1, cross(n2, n3)), sc(d2, cross(n3, n1))), sc(d3, cross(n1, n2)))
    return [x / D for x in num]

O = [Q5(), Q5(), Q5()]; out = {}; allok = True; third = Q5(F(1, 3))
for name in sys.argv[1:] or ("cube", "tetrahedron", "octahedron", "icosahedron", "dodecahedron"):
    V = solid(name); Vf = np.array([f(v) for v in V]); Fl, _ = facets(Vf); tets = []
    for vs in Fl:
        if len(vs) == 3: tets.append([V[i] for i in vs])
        else:
            C = [sum((V[i][r] for i in vs), Q5()) / len(vs) for r in range(3)]
            for a, b in zip(vs, vs[1:] + vs[:1]): tets.append([C, V[a], V[b]])
    solidvol = xvol(V, Fl); body = solidvol * Q5(F(8, 9))
    corners = {}; EX = []; key = {}
    for T in tets:
        tet = [O] + T
        for X in T:
            corners.setdefault(tuple(np.round(f(X), 9)), []).append([add(X, sc(third, sub(Y, X))) for Y in tet])
            for Y in tet:
                if Y is X: continue
                q = add(X, sc(third, sub(Y, X))); k = tuple(np.round(f(q), 9))
                if k not in key: key[k] = len(EX); EX.append(q)
    EXf = np.array([f(q) for q in EX]); HF, H = facets(EXf); hullvol = xvol(EX, HF)
    HP = [plane(EX[vs[0]], EX[vs[1]], EX[vs[2]]) for vs in HF]
    pits = []
    for X, cs in corners.items():
        Pts = []
        for c in cs:
            cf = np.array([f(q) for q in c]); hp = ConvexHull(cf); eqs = np.vstack([hp.equations, H.equations])
            A = np.hstack([eqs[:, :3], np.linalg.norm(eqs[:, :3], axis=1)[:, None]])
            r = linprog([0, 0, 0, -1], A_ub=A, b_ub=-eqs[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
            if r.x[3] > 1e-9: Pts += list(HalfspaceIntersection(eqs, r.x[:3]).intersections)
        if not Pts: continue
        Pts = np.unique(np.round(np.array(Pts), 9), axis=0)
        planes = list(HP)
        for c in cs:
            Fc, _ = facets(np.array([f(q) for q in c]))
            for vs in Fc: planes.append(plane(c[vs[0]], c[vs[1]], c[vs[2]]))
        pf = [(f(n), float(d)) for n, d in planes]; E = []
        for q in Pts:
            tight = [i for i, (n, d) in enumerate(pf) if abs(n @ q - d) < 1e-7 * max(1, np.linalg.norm(n))]
            for a, b, cc in itertools.combinations(tight, 3):
                if abs(np.linalg.det(np.array([pf[a][0], pf[b][0], pf[cc][0]]))) > 1e-6:
                    x = solve3([planes[a], planes[b], planes[cc]])
                    if np.linalg.norm(f(x) - q) > 1e-7: raise SystemExit(f"{name}: exact solve mismatch at {q}")
                    E.append(x); break
            else: raise SystemExit(f"{name}: no exact vertex for {q}")
        Ef = np.array([f(x) for x in E]); Fp, hp = facets(Ef)
        pits.append((len(hp.vertices), len(Fp), xvol(E, Fp)))
    kinds = {}
    for nc, nf, v in pits: kinds.setdefault((nc, nf, v), []).append(v)
    tot = sum((v for *_, v in pits), Q5())
    ok = (body + tot - hullvol) == Q5()
    share = tot / hullvol if pits else Q5()
    allok &= ok
    print(f"{name}: solid {solidvol}; body {body}; hull {hullvol}; pits {len(pits)}, total {tot}; share {share} = {float(share)*100:.4f}%; body+pits=hull exactly: {ok}", flush=True)
    for (nc, nf, v), lst in kinds.items(): print(f"   pit kind x{len(lst)}: {nc} corners, {nf} faces, volume {v} = {float(v):.6f}", flush=True)
    out[name] = dict(solid=str(solidvol), body=str(body), hull=str(hullvol), pits=len(pits), pit_total=str(tot), share=str(share),
                     kinds=[dict(count=len(l), corners=nc, faces=nf, volume=str(v)) for (nc, nf, v), l in kinds.items()], exact_check=ok)
json.dump(out, open("hullfill_q5.json", "w"), indent=1)
if "icosahedron" in out:
    ok_ctrl = out["icosahedron"]["kinds"][0]["volume"] == str(Q5(F(5, 162), F(1, 54)))
    print("control: icosahedron reproduces the sympy result:", ok_ctrl); allok &= ok_ctrl
print("FINAL ok" if allok else "FINAL FAIL")
