# Pilot for the Lean formalisation of the hemipolyhedra as t = 0 Hybrid-Vacuus members (possibility + impossibility).
# Exact arithmetic in Z[sqrt d] (d = 5 or 2), the same number model and the same checks as the Lean file; floats only to
# propose face candidates (scipy), every face is then verified exactly. Writes HybridHemi/Data.lean for the Lean project.
import itertools, sys, math
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

class Q:
    __slots__ = ('a', 'b', 'd')
    def __init__(s, a, b=0, d=5): s.a, s.b, s.d = int(a), int(b), d
    def __add__(s, o): return Q(s.a + o.a, s.b + o.b, s.d)
    def __sub__(s, o): return Q(s.a - o.a, s.b - o.b, s.d)
    def __neg__(s): return Q(-s.a, -s.b, s.d)
    def __mul__(s, o): return Q(s.a * o.a + s.d * s.b * o.b, s.a * o.b + s.b * o.a, s.d)
    def __eq__(s, o): return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def iszero(s): return s.a == 0 and s.b == 0
    def pos(s):  # same rule as Lean posB
        a, b, d = s.a, s.b, s.d
        if a >= 0 and b >= 0: return a > 0 or b > 0
        if a <= 0 and b <= 0: return False
        if a > 0: return d * b * b < a * a
        return a * a < d * b * b
    def f(s): return s.a + s.b * math.sqrt(s.d)
    def __repr__(s): return f"{s.a}+{s.b}r{s.d}"

def vsub(u, v): return tuple(x - y for x, y in zip(u, v))
def vadd(u, v): return tuple(x + y for x, y in zip(u, v))
def vneg(u): return tuple(-x for x in u)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(u, v, w): return dot(cross(u, v), w)

def sides(C): return list(zip(C, C[1:] + C[:1]))

def sign_perms(p, d, allperm=False):
    out = []
    perms = set(itertools.permutations(range(3))) if allperm else [(0, 1, 2), (1, 2, 0), (2, 0, 1)]
    for pm in perms:
        q = tuple(p[i] for i in pm)
        for s in itertools.product([1, -1], repeat=3):
            v = tuple(Q(s[i] * q[i][0], s[i] * q[i][1], d) for i in range(3))
            if v not in out: out.append(v)
    return out

def faces_of(V):
    F = np.array([[x.f() for x in v] for v in V]); h = ConvexHull(F); seen = []
    for eq in h.equations:
        if any(np.allclose(eq, e, atol=1e-7) for e in seen): continue
        seen.append(eq)
    faces = []
    for eq in seen:
        idx = [i for i in range(len(V)) if abs(F[i] @ eq[:3] + eq[3]) < 1e-7]
        c = F[idx].mean(0); n = eq[:3]; u = F[idx[0]] - c; w = np.cross(n, u)
        idx.sort(key=lambda i: math.atan2((F[i] - c) @ w, (F[i] - c) @ u))  # CCW seen from outside
        k = idx.index(min(idx)); faces.append(idx[k:] + idx[:k])
    return faces

def face_ok(V, f):
    n = cross(vsub(V[f[1]], V[f[0]]), vsub(V[f[2]], V[f[0]]))
    if len(f) < 3 or len(set(f)) != len(f): return False
    if not all(dot(n, vsub(V[i], V[f[0]])).iszero() for i in f): return False
    if not all((-dot(n, vsub(V[i], V[f[0]]))).pos() for i in range(len(V)) if i not in f): return False
    for p, q in sides(f):
        for k in f:
            if k != p and k != q and not dot(n, cross(vsub(V[q], V[p]), vsub(V[k], V[p]))).pos(): return False
    return True

def two_colour(F):
    ds = {}
    for fi, f in enumerate(F):
        for s in sides(f): ds[s] = fi
    col = {0: 0}; stack = [0]; ok = True
    while stack:
        fi = stack.pop()
        for p, q in sides(F[fi]):
            g = ds[(q, p)]
            if g not in col: col[g] = 1 - col[fi]; stack.append(g)
            elif col[g] == col[fi]: ok = False
    return ok, col

def analyse(name, V, D_pred=None):
    F = faces_of(V)
    assert all(face_ok(V, f) for f in F), name + ': face check'
    dsides = [s for f in F for s in sides(f)]
    assert all(dsides.count(s) == 1 and dsides.count((s[1], s[0])) == 1 for s in dsides), name + ': closed'
    if D_pred is None:
        ok, col = two_colour(F)
        D = [F[i] for i in range(len(F)) if (not ok) or col[i] == 0]; K = [F[i] for i in range(len(F)) if ok and col[i] == 1]
    else:
        D = [f for f in F if D_pred(f)]; K = [f for f in F if not D_pred(f)]; ok = True
    def isedge(p, q): return (p, q) in dsides or (q, p) in dsides
    alt = ok and all(any((q, p) in sides(g) for g in K) for f in D for p, q in sides(f)) and \
          all(any((q, p) in sides(g) for g in D) for g in K for p, q in sides(g))
    # equators: for each directed side, the in-plane vertex set and a cycle of hull edges through it
    E = []; bwhole = True; witness = None
    for (a, b) in dsides:
        S = [i for i in range(len(V)) if det3(V[a], V[b], V[i]).iszero()]
        nb = {i: [j for j in S if j != i and isedge(i, j)] for i in S}
        if all(len(nb[i]) == 2 for i in S):
            C = [a]; prev = None; cur = a
            while True:
                nxt = [j for j in nb[cur] if j != prev][0]
                if nxt == a: break
                C.append(nxt); prev, cur = cur, nxt
            if sorted(C) != sorted(S): bwhole = False
            k = C.index(min(C)); C = C[k:] + C[:k]
            if C[1] > C[-1]: C = [C[0]] + C[1:][::-1]
            if C not in E: E.append(C)
        else:
            bwhole = False
            if witness is None:
                for x in (a, b):
                    y = b if x == a else a
                    if nb[x] == [y]: witness = (x, y, len(S)); break
    return dict(F=F, D=D, K=K, E=E if bwhole else [], alt=alt, bwhole=bwhole, witness=witness, dsides=dsides, ok2=ok)

r5 = 5; r2 = 2
hulls = {}
hulls['octa'] = ([tuple(Q(s if i == j else 0, 0, 5) for j in range(3)) for i in range(3) for s in (1, -1)], 5)
hulls['cubo'] = (sign_perms(((1, 0), (1, 0), (0, 0)), 5), 5)
# icosidodecahedron, scaled by 4: cyclic perms of (0,0,+-(2+2r5)) and (+-2, +-(1+r5), +-(3+r5))
hulls['icosi'] = (sign_perms(((0, 0), (0, 0), (2, 2)), 5) + sign_perms(((2, 0), (1, 1), (3, 1)), 5), 5)
# rhombicuboctahedron: all perms of (+-1, +-1, +-(1+r2))
hulls['rco'] = (sign_perms(((1, 0), (1, 0), (1, 1)), 2, allperm=True), 2)
# rhombicosidodecahedron, scaled by 2: cyclic perms of (+-2,+-2,+-(4+2r5)), (+-(3+r5), +-(1+r5), +-(2+2r5)), (+-(5+r5), 0, +-(3+r5))
hulls['rid'] = (sign_perms(((2, 0), (2, 0), (4, 2)), 5) + sign_perms(((3, 1), (1, 1), (2, 2)), 5) + sign_perms(((5, 1), (0, 0), (3, 1)), 5), 5)
# control: truncated octahedron, cyclic perms of (0,+-1,+-2) and (0,+-2,+-1)
hulls['toct'] = (sign_perms(((0, 0), (1, 0), (2, 0)), 5) + sign_perms(((0, 0), (2, 0), (1, 0)), 5), 5)
counts = dict(octa=6, cubo=12, icosi=30, rco=24, rid=60, toct=24)
res = {}
for nm, (V, d) in hulls.items():
    assert len(V) == counts[nm], (nm, len(V))
octa_pred = lambda V: (lambda f: (sum(x.a for x in V[f[0]]) * sum(x.a for x in V[f[1]]) * sum(x.a for x in V[f[2]])) > 0)
rows = []
res['octa'] = analyse('octa', hulls['octa'][0], octa_pred(hulls['octa'][0]))
res['cubo_sq'] = analyse('cubo', hulls['cubo'][0], lambda f: len(f) == 4)
res['cubo_tri'] = analyse('cubo', hulls['cubo'][0], lambda f: len(f) == 3)
res['icosi_pent'] = analyse('icosi', hulls['icosi'][0], lambda f: len(f) == 5)
res['icosi_tri'] = analyse('icosi', hulls['icosi'][0], lambda f: len(f) == 3)
for nm in ('rco', 'rid', 'toct'): res[nm] = analyse(nm, hulls[nm][0])
hv = dict(octa='octa', cubo_sq='cubo', cubo_tri='cubo', icosi_pent='icosi', icosi_tri='icosi', rco='rco', rid='rid', toct='toct')
print('row | faces | dug | kept | alternating | (b) whole | equators (sizes) | witness (a, b, |S|)')
for k, r in res.items():
    print(k, len(r['F']), len(r['D']), len(r['K']), r['alt'], r['bwhole'], [len(C) for C in r['E']], r['witness'])
    if k in ('rco', 'rid'):
        print('   colour classes by face size: D', sorted(set(len(f) for f in r['D'])), [len(f) for f in r['D']].count(4), 'squares in D;',
              'K', sorted(set(len(f) for f in r['K'])), [len(f) for f in r['K']].count(4), 'squares in K')
# (c) walls: each edge in exactly one dug face; every edge on exactly one equator
for k in ('octa', 'cubo_sq', 'cubo_tri', 'icosi_pent', 'icosi_tri'):
    r = res[k]; Ds = [s for f in r['D'] for s in sides(f)]; Es = [s for C in r['E'] for s in sides(C)]
    w = all(Ds.count(s) + Ds.count((s[1], s[0])) == 1 for s in r['dsides'])
    e = all(Es.count(s) + Es.count((s[1], s[0])) == 1 for s in r['dsides'])
    V = hulls[hv[k]][0]
    sym = all(any(V[j] == vneg(V[i]) for j in C) for C in r['E'] for i in C)
    print(k, 'walls once', w, '| each edge on one equator', e, '| equators centrally symmetric', sym, '| t=0 faces', len(r['K']), '+', len(r['E']))
# (d) equal-edge constants
stops = {}
for k in ('octa', 'cubo_sq', 'cubo_tri', 'icosi_pent', 'icosi_tri'):
    r = res[k]; V = hulls[hv[k]][0]; consts = set()
    for f in r['D']:
        s = V[f[0]]
        for i in f[1:]: s = vadd(s, V[i])
        for i in f: consts.add((len(f), dot(s, s), dot(s, V[i]), dot(V[i], V[i])))
    L = set(dot(vsub(V[p], V[q]), vsub(V[p], V[q])) for p, q in r['dsides'])
    assert len(consts) == 1 and len(L) == 1, k
    (kk, A, B, C), = consts; L, = L; stops[k] = (kk, A, B, C, L)
    t = sp.symbols('t'); R = sp.sqrt(5)
    val = lambda q: q.a + q.b * R
    sol = sp.solve(sp.Eq(t**2 * val(A) / kk**2 - 2 * t * val(B) / kk + val(C), val(L)), t)
    print(k, 'k A B C L =', kk, A, B, C, L, '| roots', [sp.nsimplify(sp.radsimp(x)) for x in sol], [float(x) for x in sol])
# control that must fail: truncated octahedron passes (b)?
print('CONTROL truncated octahedron (b) whole =', res['toct']['bwhole'], '(must be False)')
# (iv) antiprisms n = 3..12 exactly (minimal polynomials): which vertices lie in the plane through O and the top edge t0 t1
x = sp.symbols('x')
def nonzero(e): return sp.minimal_polynomial(e, x) != x
aok = True
for n in range(3, 13):
    th = sp.pi / n; h = sp.Symbol('h', positive=True)
    # uniform height: 4h^2 = 2cos(th) - 2cos(2th)
    hu = sp.sqrt(2 * sp.cos(th) - 2 * sp.cos(2 * th)) / 2
    top = lambda k: (sp.cos((2 * k - 1) * th), sp.sin((2 * k - 1) * th), hu)
    bot = lambda k: (sp.cos(2 * k * th), sp.sin(2 * k * th), -hu)
    t0, t1 = top(0), top(1)
    def inpl(v): return not nonzero(sp.expand(det3(t0, t1, v)))
    S = [('t', k) for k in range(n) if inpl(top(k))] + [('b', k) for k in range(n) if inpl(bot(k))]
    nbr_in = [nm for nm, v in (('t-1', top(-1)), ('b0', bot(0)), ('b-1', bot(-1))) if inpl(v)]
    print('antiprism n =', n, '| in-plane vertices', S, '| neighbours of t0 (other than t1) in plane:', nbr_in)
    if n >= 4 and nbr_in: aok = False
    if n == 3 and not nbr_in: aok = False   # positive control: n = 3 is the octahedron, which passes
# write Lean data
def lq(q): return f"⟨{q.a}, {q.b}⟩"
def lv(v): return "⟨" + ", ".join(lq(c) for c in v) + "⟩"
def ll(L): return "[" + ", ".join("[" + ", ".join(map(str, f)) + "]" for f in L) + "]"
out = ["import HybridHemi.Basic", "", "/-! Exact data (generated): vertices in ℤ[√d], faces counter-clockwise seen from outside,",
       "dug faces `D`, kept faces `K` (for the failing hulls: the two colour classes), equators `E`. -/", "",
       "namespace HybridHemi", "set_option maxRecDepth 100000", ""]
for nm, key, title in [('octa', 'octa', 'Octahedron ±eᵢ; D = the four triangles with an even number of minus signs.'),
                       ('cuboSq', 'cubo_sq', 'Cuboctahedron, permutations of (±1,±1,0); D = the six squares.'),
                       ('cuboTri', 'cubo_tri', 'Cuboctahedron; D = the eight triangles.'),
                       ('icosiPent', 'icosi_pent', 'Icosidodecahedron scaled by 4; D = the twelve pentagons.'),
                       ('icosiTri', 'icosi_tri', 'Icosidodecahedron scaled by 4; D = the twenty triangles.'),
                       ('rco', 'rco', 'Rhombicuboctahedron, permutations of (±1,±1,±(1+√2)); D, K = the two colour classes.'),
                       ('rid', 'rid', 'Rhombicosidodecahedron scaled by 2; D, K = the two colour classes.'),
                       ('toct', 'toct', 'Control: truncated octahedron, permutations of (0,±1,±2); D, K = a two-colouring.')]:
    r = res[key]; V, d = hulls[hv[key]]
    out.append(f"/-- {title} -/")
    out.append(f"def {nm} : Hull {d} where")
    out.append("  V := [" + ",\n    ".join(lv(v) for v in V) + "]")
    out.append("  D := " + ll(r['D'])); out.append("  K := " + ll(r['K'])); out.append("  E := " + ll(r['E'])); out.append("")
out.append("end HybridHemi")
open(sys.argv[1], 'w').write("\n".join(out) + "\n")
import json
json.dump({k: [str(x) for x in v] for k, v in stops.items()}, sys.stdout); print()
json.dump({k: res[k]['witness'] for k in ('rco', 'rid', 'toct')}, sys.stdout); print()
good = all(res[k]['alt'] and res[k]['bwhole'] for k in ('octa', 'cubo_sq', 'cubo_tri', 'icosi_pent', 'icosi_tri')) and \
       not res['toct']['bwhole'] and not res['rco']['bwhole'] and not res['rid']['bwhole'] and res['rco']['alt'] and res['rid']['alt'] and aok
print('FINAL ok' if good else 'FINAL FAIL')
