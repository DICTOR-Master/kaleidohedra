"""Prior art for the seven open cap leads (caps.json rows 9, 10, 11, 12, 13, 53, 75), 30 Dec 2026.
Purpose: decide exactly whether any rebuilt Goldberg solid (or other exactly built known space-filler of our Goldberg
studies) is congruent or similar to a lead, as was done for row 50 (prior_art_row50.py).
Method (exact; Fractions for rational solids, sympy expand for the leads in Q(sqrt3), Q(sqrt6)):
  1. Each lead is rebuilt from its definition S = P (+) K: P from geom.py's frame (cube (+-1)^3; truncated tetrahedron
     even-signed permutations of (3,1,1); truncated octahedron permutations of (0,+-1,+-2)), K = caps.json's exact
     corners (g = sqrt k of the field) scaled to side e(P). Every corner of caps.json (floats) is matched to one exact
     point P_i + K_j, every caps.json face is checked exactly to be planar with all corners on one side (convexity), and
     no other point P_i + K_j lies outside (so S is exactly the hull).
  2. Invariants: face-size multiset and corner-degree multiset (the face-vertex row), exact symmetry order (incidence
     automorphisms preserving every squared distance), central symmetry (-S + t = S).
  3. Every candidate with the same face-vertex row: combinatorial isomorphism of the vertex-face incidence graphs
     (networkx), then SIMILARITY: an incidence isomorphism under which all squared distances scale by one factor (this
     includes mirror images). Similar => the lead is that known solid (at that member).
Candidates: goldberg-builds.json (examples; slider families at two members, as prior_art_row50.py), the exact parents
of the division atlas (dc_parents.json), the 16 Area3Row*.lean cells (13-II, 13-II-0, 13-IV, 13-V, 14-IV, 14-V, 14-V-0,
...), 14-II (g23lib), 14-VI (g14lib), 14-VIII (g8lib, region 3 of the 13-I family; plus the exact count of antiparallel face
pairs over the whole region), 8-XX (Part IV exact_xx), the Part VII honeycomb cells 12-II-0, 12-III-0, 12-VII-0 and 12-X (12-VI
as its member with P at the centre; plus an exact test of membership in the Euclidean 12-X family for every P, L, d), the
rhombic dodecahedron and the trapezo-rhombic dodecahedron. Controls: turned, mirrored and scaled copies of each lead must be
found similar, stretched copies must not; the 12-X membership test must accept two Euclidean members and reject an affine one.
Run: python prior_art_leads.py DATA_DIR [builds|extras|all]"""
import json, sys, os, re, itertools, glob
from fractions import Fraction as Fr
from collections import Counter
import networkx as nx
from networkx.algorithms import isomorphism as iso
import sympy as sp

D = sys.argv[1]
MODE = sys.argv[2] if len(sys.argv) > 2 else 'all'
LEADS = [9, 10, 11, 12, 13, 53, 75]
sys.path.insert(0, os.path.join(D, 'g14'))

# ---------- exact arithmetic helpers (sympy for irrational, Fraction otherwise) ----------
def isz(x):
    if isinstance(x, (Fr, int)):
        return x == 0
    return sp.expand(x) == 0 or sp.nsimplify(sp.radsimp(x)) == 0

def sgn(x):
    if isinstance(x, (Fr, int)):
        return (x > 0) - (x < 0)
    x = sp.expand(x)
    if x == 0:
        return 0
    v = sp.N(x, 60)
    assert abs(v) > 1e-40, ('sign undecided', x)
    return 1 if v > 0 else -1

def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def d2(a, b):
    s = dot(sub(a, b), sub(a, b))
    return s if isinstance(s, (Fr, int)) else sp.expand(s)

def hull(P):
    """faces (as frozensets of corner indices of the corners only) of the convex hull of exact points P"""
    n = len(P); planes = []
    for i, j, k in itertools.combinations(range(n), 3):
        nv = cross(sub(P[j], P[i]), sub(P[k], P[i]))
        if all(isz(t) for t in nv):
            continue
        d = dot(nv, P[i])
        s = [sgn(dot(nv, q) - d) for q in P]
        if 1 in s and -1 in s:
            continue
        on = frozenset(m for m in range(n) if s[m] == 0)
        if on not in planes:
            planes.append(on)
    faces = []
    for f in planes:  # keep the corners of each face polygon (drop points between two others)
        keep = set(f)
        for m in f:
            for a, b in itertools.combinations([x for x in f if x != m], 2):
                if all(isz(t) for t in cross(sub(P[b], P[a]), sub(P[m], P[a]))):
                    u = dot(sub(P[m], P[a]), sub(P[b], P[a])); w = dot(sub(P[b], P[a]), sub(P[b], P[a]))
                    if sgn(u) > 0 and sgn(w - u) > 0:
                        keep.discard(m)
        faces.append(frozenset(keep))
    verts = sorted(set().union(*faces))
    idx = {v: i for i, v in enumerate(verts)}
    return [P[v] for v in verts], [frozenset(idx[v] for v in f) for f in faces]

def row(V, F):
    fs = Counter(len(f) for f in F)
    deg = Counter(sum(1 for f in F if v in f) for v in range(len(V)))
    code = lambda C: ''.join(str(C.get(k, 0)) if C.get(k, 0) < 10 else '(%d)' % C[k] for k in range(max(C), 2, -1))
    return fs, deg, '%s-%s' % (code(fs), code(deg))

def graph(V, F):
    G = nx.Graph()
    for v in range(len(V)):
        G.add_node(('v', v), t='v')
    for i, f in enumerate(F):
        G.add_node(('f', i), t='f%d' % len(f))
        for v in f:
            G.add_edge(('f', i), ('v', v))
    return G

def vmaps(A, B, limit=None):
    GA, GB = graph(*A), graph(*B)
    gm = iso.GraphMatcher(GA, GB, node_match=lambda x, y: x['t'] == y['t'])
    for m in gm.isomorphisms_iter():
        yield {a[1]: b[1] for a, b in m.items() if a[0] == 'v'}

def similar_under(A, B, m):
    VA, VB = A[0], B[0]
    pairs = list(itertools.combinations(range(len(VA)), 2))
    i0, j0 = pairs[0]
    a0, b0 = d2(VA[i0], VA[j0]), d2(VB[m[i0]], VB[m[j0]])
    for i, j in pairs[1:]:
        if not isz(d2(VB[m[i]], VB[m[j]]) * a0 - d2(VA[i], VA[j]) * b0):
            return False
    return True

def compare(A, B):
    """returns (combinatorially isomorphic, similar)"""
    GA, GB = graph(*A), graph(*B)
    if not nx.is_isomorphic(GA, GB, node_match=lambda x, y: x['t'] == y['t']):
        return False, False
    for m in vmaps(A, B):
        if similar_under(A, B, m):
            return True, True
    return True, False

def normal(V, f):
    f = sorted(f); a = V[f[0]]
    for b, c in itertools.combinations(f[1:], 2):
        n = cross(sub(V[b], a), sub(V[c], a))
        if not all(isz(t) for t in n):
            cen = tuple(sum(v[k] for v in V) for k in range(3))
            # outward: (centroid*|V| - |V| a) . n < 0
            if sgn(dot(n, tuple(cen[k] - len(V) * a[k] for k in range(3)))) > 0:
                n = tuple(-t for t in n)
            return n
    raise ValueError

def antiparallel_face_pairs(A):
    """number of pairs of faces with opposite outward normals (affine-invariant)"""
    V, F = A; N = [normal(V, f) for f in F]; c = 0
    for i, j in itertools.combinations(range(len(F)), 2):
        if all(isz(t) for t in cross(N[i], N[j])) and sgn(dot(N[i], N[j])) < 0:
            c += 1
    return c

def edges(A):
    V, F = A; E = set()
    for f in F:
        for a, b in itertools.combinations(sorted(f), 2):
            if sum(1 for g in F if a in g and b in g) == 2:
                E.add((a, b))
    return sorted(E)

def parallel_classes(A):
    """sizes of the classes of mutually parallel edges (affine-invariant), largest first"""
    V, F = A; E = edges(A); cl = []
    for e in E:
        d = sub(V[e[1]], V[e[0]])
        for c in cl:
            d0 = sub(V[c[0][1]], V[c[0][0]])
            if all(isz(t) for t in cross(d, d0)):
                c.append(e); break
        else:
            cl.append([e])
    return sorted((len(c) for c in cl), reverse=True), cl

def forced_parallel_ok(A, B, classB):
    """is there an incidence isomorphism B -> A taking the edge class classB of B (mutually parallel) to mutually parallel
    edges of A?  (affine-invariant test for families in which classB stays parallel)"""
    VA = A[0]
    for m in vmaps(B, A):
        ds = [sub(VA[m[e[1]]], VA[m[e[0]]]) for e in classB]
        if all(all(isz(t) for t in cross(ds[0], d)) for d in ds[1:]):
            return True
    return False

def sym_order(A):
    return sum(1 for m in vmaps(A, A) if similar_under(A, A, m))

def centrally_symmetric(A):
    V = A[0]; n = len(V)
    c2 = tuple(sum(v[k] for v in V) * sp.Rational(2, n) for k in range(3))
    S = set()
    for v in V:
        w = tuple(sp.expand(c2[k] - v[k]) for k in range(3))
        if not any(all(isz(w[k] - u[k]) for k in range(3)) for u in V):
            return False
    return True

# ---------- leads ----------
caps = json.load(open(os.path.join(D, 'caps.json')))
def P_of(name):
    if name == 'cube':
        return [tuple(sp.Integer(x) for x in v) for v in itertools.product((1, -1), repeat=3)]
    if name == 'truncated tetrahedron':
        out = set()
        for p in itertools.permutations((3, 1, 1)):
            for s in itertools.product((1, -1), repeat=3):
                if s.count(-1) % 2 == 0:
                    out.add(tuple(sp.Integer(a * b) for a, b in zip(p, s)))
        return sorted(out)
    if name == 'truncated octahedron':
        out = set()
        for p in itertools.permutations((0, 1, 2)):
            for s in itertools.product((1, -1), repeat=3):
                out.add(tuple(sp.Integer(a * b) for a, b in zip(p, s)))
        return sorted(out)
    raise KeyError(name)

def lead(i):
    r = caps[i]
    k = {'Q': 1, 'Q(sqrt3)': 3, 'Q(sqrt6)': 6, 'Q(sqrt2)': 2}[r['field']]
    g = sp.sqrt(k)
    K = [tuple(sp.sympify(c, locals={'g': g}) for c in q) for q in r['K']]
    P = P_of(r['solid'])
    e2 = min(d2(a, b) for a, b in itertools.combinations(P, 2))
    s2 = sp.expand(d2(K[0], K[1]))
    for a, b in itertools.combinations(K, 2):
        assert isz(d2(a, b) - s2), 'K not regular'
    lam = sp.sqrt(e2 / s2)
    cand = [tuple(sp.expand(p[t] + lam * q[t]) for t in range(3)) for p in P for q in K]
    V = []
    for cf in r['corners_float']:
        best = min(cand, key=lambda c: sum((float(c[t]) - cf[t]) ** 2 for t in range(3)))
        assert sum((float(best[t]) - cf[t]) ** 2 for t in range(3)) < 1e-18
        V.append(best)
    F = [frozenset(f) for f in r['faces']]
    # exact check: each face planar, all corners and all candidate points on one side
    for f in r['faces']:
        a, b = V[f[0]], V[f[1]]
        nv = None
        for c in f[2:]:
            nv = cross(sub(b, a), sub(V[c], a))
            if not all(isz(t) for t in nv):
                break
        d = dot(nv, a)
        for c in f:
            assert isz(dot(nv, V[c]) - d), ('face not planar', i, f)
        ss = set(sgn(dot(nv, q) - d) for q in cand)
        assert not (1 in ss and -1 in ss), ('not a supporting plane', i, f)
    assert len(set(V)) == len(V) == r['V'] and len(F) == r['F']
    return (V, F)

def load_extras():
    out = []
    par = json.load(open(os.path.join(D, 'dc_parents.json')))
    for k, e in par.items():
        P = [tuple(Fr(c) for c in q) for q in e['points']]
        out.append(('atlas parent ' + k, P))
    for fn in sorted(glob.glob(os.path.join(D, 'lean', 'Area3Row*.lean'))):
        S = open(fn).read()
        defs = re.findall(r'def (rv\w+) : Fin (\d+) → Space := !\[(.*)\]', S)
        nm, n, body = defs[-1]
        pts = re.findall(r'!₂\[([^\]]*)\]', body)
        P = [tuple(Fr(x.strip().strip('()')) for x in p.split(',')) for p in pts]
        assert len(P) == int(n)
        out.append((os.path.basename(fn)[:-5] + ' (' + nm + ')', P))
    sys.path.insert(0, os.path.join(D, 'g14'))
    import g23lib, g14lib
    for c, s in ((Fr(9, 4), Fr(9, 20)), (Fr(1), Fr(1, 4)), (Fr(4), Fr(1, 10)), (Fr(1, 4), Fr(3, 4))):
        Vs, F, H, t = g23lib.cell('14II', c, s)
        nu = sp.sqrt(sp.Rational(c.numerator, c.denominator))
        out.append(('14-II (g23lib, c=%s, s=%s)' % (c, s), [(sp.Rational(v[0].numerator, v[0].denominator), sp.Rational(v[1].numerator, v[1].denominator), nu * sp.Rational(v[2].numerator, v[2].denominator)) for v in Vs]))
    for Dd, G in ((Fr(3, 4), Fr(1, 2)), (Fr(3, 4), Fr(1, 3)), (Fr(1, 2), Fr(1, 2)), (Fr(1), Fr(3, 4))):
        Vs, F = g14lib.cell(Dd, G)[:2]
        d = sp.sqrt(sp.Rational(Dd.numerator, Dd.denominator)); h = sp.sqrt(sp.Rational(G.numerator, G.denominator))
        R = lambda q: sp.Rational(q.numerator, q.denominator)
        out.append(('14-VI (g14lib, D=%s, G=%s)' % (Dd, G), [(R(v[0]), R(v[1]) / d, R(v[2]) / h) for v in Vs]))
    # 8-XX = half of the trapezoidal honeycomb cell 12-V by x = 0 (Part IV exact_xx.py, its four parameter sets)
    sys.path.insert(0, os.path.join(D, 'p4'))
    import contextlib, io
    with contextlib.redirect_stdout(io.StringIO()):   # exact_parts runs its own checks on import; keep them out of this log
        import exact_xx, exact_parts
    for prm in [s[1] for s in exact_xx.SETS]:
        H = exact_xx.cell(*prm)[0] + [((Fr(1), Fr(0), Fr(0)), Fr(0))]
        out.append(('8-XX (Part IV exact_xx, c,g,T,B,k,k\' = %s)' % ','.join(str(x) for x in prm), exact_parts.polytope(H)))
    import g8lib  # 14-VIII = region 3 (t < D < 1/4 + t^2, t = |1/2 - 2a|) of the 13-I Dirichlet family; true z = sqrt(D) zeta
    for a, Dd in ((Fr(5, 32), Fr(7, 32)), (Fr(1, 8), Fr(9, 32)), (Fr(3, 16), Fr(3, 16)), (Fr(1, 4), Fr(1, 8)), (Fr(1, 4), Fr(3, 16))):
        Vs = g8lib.own_cell(a, Dd)[0]
        h = sp.sqrt(sp.Rational(Dd.numerator, Dd.denominator)); R = lambda q: sp.Rational(q.numerator, q.denominator)
        out.append(('14-VIII (g8lib region 3, a=%s, D=%s)' % (a, Dd), [(R(v[0]), R(v[1]), h * R(v[2])) for v in Vs]))
    # Part VII honeycomb cells (p7_honeycomb.py's construction, copied): prism over the parallelogram +-u +-v, caps of four
    # quadrilaterals over e = b u + a v; H = 0 gives the -0 forms
    def honey(u, v, H, rt, rb, et=(0, 0), eb=(0, 0)):
        u = tuple(map(Fr, u)); v = tuple(map(Fr, v)); H = Fr(H)
        xy = lambda s, t: (s * u[0] + t * v[0], s * u[1] + t * v[1])
        P = []
        for sg, r, (b, a) in ((1, Fr(rt), tuple(map(Fr, et))), (-1, Fr(rb), tuple(map(Fr, eb)))):
            zc = sg * H; zm = zc + sg * r; za = zc + 2 * sg * r
            for s in (-1, 1):
                for t in (-1, 1): P.append((*xy(s, t), zc))
            for q in [xy(1, a), xy(-1, a), xy(b, 1), xy(b, -1)]: P.append((*q, zm))
            P.append((*xy(b, a), za))
        return list(dict.fromkeys(P))
    out.append(('12-II-0 (p7 honeycomb, rectangle)', honey((2, 0), (0, 1), 0, Fr(1, 2), Fr(1, 2))))
    out.append(('12-III-0 (p7 honeycomb, rhomb, eccentric)', honey((1, 1), (1, -1), 0, Fr(1, 2), Fr(1, 2), (Fr(1, 3), Fr(1, 5)), (Fr(1, 3), Fr(1, 5)))))
    out.append(('12-III-0 (p7 honeycomb, rhomb, eccentric, unequal caps)', honey((1, 1), (1, -1), 0, Fr(1, 2), Fr(1, 3), (Fr(1, 3), Fr(1, 5)), (Fr(-1, 4), Fr(1, 6)))))
    out.append(('12-VII-0 (p7 honeycomb, parallelogram)', honey((2, 0), (1, 1), 0, Fr(1, 2), Fr(1, 2))))
    # Part VII 12-X (p7_x.py's construction, copied; AFFINE frame: only affine-invariant tests are meaningful)
    E3 = [(Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(0), Fr(1))]
    bary = lambda w: tuple(sum(wi * e[k] for wi, e in zip(w, E3)) for k in range(2))
    def xsolid(Pb, L, d):
        a, b, c = Pb; P = bary(Pb)
        O = [bary((a + c, b + c, -c)), bary((-a, b + a, c + a)), bary((a + b, -b, c + b))]
        pts = []
        for s in (1, -1):
            pts += [(*e, s * Fr(L)) for e in E3] + [(*o, s * (Fr(L) - Fr(d))) for o in O] + [(*P, s * (Fr(L) + Fr(d)))]
        return list(dict.fromkeys(pts))
    out.append(('12-X (p7_x, affine frame, P=(1/4,1/2,1/4), L=2, d=1)', xsolid((Fr(1, 4), Fr(1, 2), Fr(1, 4)), 2, 1)))
    out.append(('12-X (p7_x, affine frame, P=(1/5,1/3,7/15), L=3, d=1/2)', xsolid((Fr(1, 5), Fr(1, 3), Fr(7, 15)), 3, Fr(1, 2))))
    out.append(('12-VI as 12-X with P at the centre (affine frame, L=2, d=1)', xsolid((Fr(1, 3),) * 3, 2, 1)))
    rd = [tuple(Fr(x) for x in v) for v in itertools.product((1, -1), repeat=3)]
    for p in set(itertools.permutations((2, 0, 0))) | set(itertools.permutations((-2, 0, 0))):
        rd.append(tuple(Fr(x) for x in p))
    out.append(('rhombic dodecahedron (12-IV control)', rd))
    # trapezo-rhombic dodecahedron: Voronoi cell of hcp (spheres of diameter 1)
    s3 = sp.sqrt(3); s6 = sp.sqrt(6)
    sites = []
    for k in range(6):
        sites.append((sp.cos(sp.pi * k / 3), sp.sin(sp.pi * k / 3), sp.Integer(0)))
    for zsgn in (1, -1):
        for k in range(3):
            ang = sp.pi / 6 + 2 * sp.pi * k / 3
            sites.append((sp.cos(ang) / s3, sp.sin(ang) / s3, zsgn * s6 / 3))
    out.append(('trapezo-rhombic dodecahedron (hcp Voronoi; 12-VI member d = L/2)', ('halfspaces', sites)))
    return out

def halfspace_cell(sites):
    """exact corners of {x : x.s <= |s|^2/2 for all s} (sites around the origin)"""
    pl = [(s, sp.expand(dot(s, s) / 2)) for s in sites]
    V = []
    for a, b, c in itertools.combinations(pl, 3):
        M = sp.Matrix([a[0], b[0], c[0]])
        if sp.simplify(M.det()) == 0:
            continue
        x = M.LUsolve(sp.Matrix([a[1], b[1], c[1]]))
        x = tuple(sp.radsimp(sp.expand(t)) for t in x)
        if all(sgn(sp.expand(dot(p[0], x) - p[1])) <= 0 for p in pl):
            if not any(all(isz(x[k] - y[k]) for k in range(3)) for y in V):
                V.append(x)
    return V

def builds_members():
    data = json.load(open(os.path.join(D, 'goldberg-builds.json')))['symbols']
    out = []
    for sym, ent in data.items():
        mode = ent.get('mode'); ex = ent.get('exact') or {}
        if mode == 'example' and 'example' in ex:
            out.append((sym + ' example', [tuple(sp.sympify(c) for c in q) for q in ex['example']['corners']]))
        elif mode == 'sliders' and 'corners' in ex:
            loc = {s: sp.Symbol(s) for s in ex['syms']}; syms = [loc[s] for s in ex['syms']]
            for tag, pick in (('mid', lambda lo, hi: (lo + hi) / 2), ('lo+', lambda lo, hi: lo + (hi - lo) / 5)):
                subs = {s: pick(sp.sympify(b[0], locals=loc), sp.sympify(b[1], locals=loc)) for s, b in zip(syms, ex['box'])}
                out.append((sym + ' ' + tag, [tuple(sp.sympify(c, locals=loc).subs(subs) for c in q) for q in ex['corners']]))
    return out

def to_fr(P):
    try:
        return [tuple(Fr(str(sp.Rational(c))) if not isinstance(c, Fr) else c for c in q) for q in P]
    except Exception:
        return P

def describe(A):
    pc, cl = parallel_classes(A)
    return 'antiparallel face pairs %d; parallel edge classes %s; centrally symmetric %s' % (
        antiparallel_face_pairs(A), pc, centrally_symmetric(A))

def controls(L):
    """must pass: a turned (3-4-5 rotations), mirrored and scaled copy of every lead is found similar;
    must fail: the lead stretched by 2 along z is combinatorially isomorphic but not similar"""
    R1 = ((Fr(3, 5), Fr(-4, 5), 0), (Fr(4, 5), Fr(3, 5), 0), (0, 0, 1))
    R2 = ((1, 0, 0), (0, Fr(5, 13), Fr(-12, 13)), (0, Fr(12, 13), Fr(5, 13)))
    ap = lambda M, v: tuple(sum(sp.Rational(str(M[r][k])) * v[k] for k in range(3)) for r in range(3))
    ok = True
    for i, (A, fs, deg, code) in L.items():
        V, F = A
        W = [tuple(sp.expand(sp.Rational(7, 3) * t) for t in ap(R2, ap(R1, (-v[0], v[1], v[2])))) for v in V]
        W = [tuple(sp.expand(w[k] + (1, -2, 5)[k]) for k in range(3)) for w in W]
        c1 = compare(A, (W, F))
        Z = [(v[0], v[1], 2 * v[2]) for v in V]
        c2 = compare(A, (Z, F))
        good = c1 == (True, True) and c2[1] is False
        ok &= good
        print('control lead %d: turned+mirrored+scaled copy similar %s (must be True); stretched copy similar %s (must be False) %s'
              % (i, c1[1], c2[1], 'ok' if good else 'FAIL'))
    return ok

def x12_ref(E, Pb, L, d):
    """12-X (p7_x.py's construction) with the triangle E (list of three points in the plane) and P barycentric Pb, labelled:
    top E1 E2 E3 (z = L), O1 O2 O3 (z = L - d; O_k = reflection of P in E_k E_k+1), P (z = L + d); then the bottom mirror image"""
    a, b, c = Pb
    bar = lambda w: tuple(sp.expand(sum(sp.Rational(str(wi)) * e[k] for wi, e in zip(w, E))) for k in range(2))
    P = bar(Pb); O = [bar((a + c, b + c, -c)), bar((-a, b + a, c + a)), bar((a + b, -b, c + b))]
    pts = []
    for s in (1, -1):
        pts += [(*e, s * sp.Rational(str(L))) for e in E] + [(*o, s * (sp.Rational(str(L)) - sp.Rational(str(d)))) for o in O] + \
               [(*P, s * (sp.Rational(str(L)) + sp.Rational(str(d))))]
    return pts

def x12_member(A, ref):
    """is A congruent-up-to-scale to a Euclidean 12-X member (12-VI: P at the centre)?  Exact characterisation, for some
    incidence isomorphism from the labelled reference: the seven pairs (top, bottom) are parallel (direction u), their midpoints lie
    in one plane perpendicular to u (the mid-plane mirror), the feet of E1, E2, E3 on a plane perpendicular to u form an
    equilateral triangle, and the feet of O1, O2, O3 are the reflections of the foot of P in its sides."""
    V = A[0]
    for m in vmaps(ref, A):
        a = [V[m[i]] for i in range(14)]
        u = sub(a[7], a[0])
        if not all(all(isz(t) for t in cross(u, sub(a[i + 7], a[i]))) for i in range(7)):
            continue
        mids = [tuple((a[i][k] + a[i + 7][k]) / 2 for k in range(3)) for i in range(7)]
        if not all(isz(dot(u, sub(mids[i], mids[0]))) for i in range(7)):
            continue
        uu = dot(u, u)
        f = lambda x: tuple(sp.expand(x[k] - dot(x, u) / uu * u[k]) for k in range(3))
        e = [f(a[i]) for i in range(3)]; o = [f(a[i]) for i in range(3, 6)]; p = f(a[6])
        if not (isz(d2(e[0], e[1]) - d2(e[1], e[2])) and isz(d2(e[1], e[2]) - d2(e[2], e[0]))):
            continue
        ok = True
        for k in range(3):
            e1, e2 = e[k], e[(k + 1) % 3]; w = sub(e2, e1)
            t = dot(sub(p, e1), w) / dot(w, w)
            r = tuple(2 * (e1[j] + t * w[j]) - p[j] for j in range(3))
            ok &= all(isz(r[j] - o[k][j]) for j in range(3))
        if ok:
            return True
    return False

def x12_family(L):
    s3 = sp.sqrt(3)
    EQ = [(sp.Integer(0), sp.Integer(0)), (sp.Integer(1), sp.Integer(0)), (sp.Rational(1, 2), s3 / 2)]
    AF = [(sp.Integer(0), sp.Integer(0)), (sp.Integer(1), sp.Integer(0)), (sp.Integer(0), sp.Integer(1))]
    ref = hull(x12_ref(EQ, (Fr(1, 5), Fr(1, 3), Fr(7, 15)), 3, Fr(1, 2)))
    assert len(ref[0]) == 14 and row(*ref)[2] == '(12)0-68'
    ok = True
    for name, pts, want in (('Euclidean 12-X member, P=(1/4,1/2,1/4), L=2, d=1', x12_ref(EQ, (Fr(1, 4), Fr(1, 2), Fr(1, 4)), 2, 1), True),
                            ('Euclidean 12-VI (P at the centre), L=5/2, d=1/3', x12_ref(EQ, (Fr(1, 3),) * 3, Fr(5, 2), Fr(1, 3)), True),
                            ('12-X in the affine frame (not Euclidean), must fail', x12_ref(AF, (Fr(1, 4), Fr(1, 2), Fr(1, 4)), 2, 1), False)):
        B = hull(pts)
        # turn and scale the control so that the test cannot rely on the frame
        R1 = ((Fr(3, 5), Fr(-4, 5), 0), (Fr(4, 5), Fr(3, 5), 0), (0, 0, 1)); R2 = ((1, 0, 0), (0, Fr(5, 13), Fr(-12, 13)), (0, Fr(12, 13), Fr(5, 13)))
        ap = lambda M, v: tuple(sum(sp.Rational(str(M[r][k])) * v[k] for k in range(3)) for r in range(3))
        B = ([tuple(sp.expand(2 * t) for t in ap(R2, ap(R1, v))) for v in B[0]], B[1])
        got = x12_member(B, ref)
        ok &= got == want
        print('control 12-X test: %s -> %s (must be %s)' % (name, got, want))
    for i, (A, fs, deg, code) in L.items():
        if code == '(12)0-68':
            print('lead %d a member of the 12-X / 12-VI family (Euclidean, every P, L, d): %s' % (i, x12_member(A, ref)))
    return ok

def region3_antiparallel():
    """14-VIII (region 3 of the 13-I family; one face set on the whole open region, c13_region3): the faces come from fixed
    neighbour labels (k, l, m, n); their vectors in (x, y, zeta) are linear in a, true vector (dx, dy, sqrt(D) dzeta). Two faces
    are antiparallel iff their (x, y, zeta) vectors are negatively proportional (sqrt(D) cancels). For every pair of faces: the
    values of a in (0, 1/2) where this holds (all a, or the roots of the cross product), and the most pairs at any one a."""
    import g8lib
    a0, D0 = Fr(5, 32), Fr(7, 32)
    verts, faces, Pl = g8lib.own_cell(a0, D0)
    labels = []
    for k in range(4):
        for l in range(-2, 3):
            for m in range(-2, 3):
                for n in (-1, 0, 1):
                    labels.append((k, l, m, n))
    s0 = (a0, Fr(1, 2) - a0, Fr(0))
    pts = g8lib.pts13(a0)
    keep = [lab for lab, q in zip(labels, pts) if q != s0]
    assert len(keep) == len(Pl)
    A = sp.Symbol('a', positive=True)
    def vec(lab):
        k, l, m, n = lab
        sx, sy = [(A, sp.Rational(1, 2) - A), (A - sp.Rational(1, 2), A), (-A, A - sp.Rational(1, 2)), (sp.Rational(1, 2) - A, -A)][k]
        return (sx + l - A, sy + m - (sp.Rational(1, 2) - A), sp.Integer(g8lib.PAR[k] + 2 * n))
    # check the labels against the numeric planes at a0
    for j, lab in enumerate(keep):
        v = vec(lab)
        assert all(sp.Rational(str(Pl[j][0][t] if t < 2 else Pl[j][0][2] / D0)) == v[t].subs(A, sp.Rational(str(a0))) for t in range(3))
    N = [vec(keep[j]) for j, _ in faces]
    always, special = 0, Counter()
    for i, j in itertools.combinations(range(len(N)), 2):
        cr = [sp.expand(t) for t in cross(N[i], N[j])]
        if all(t == 0 for t in cr):
            if sgn(dot(N[i], N[j]).subs(A, sp.Rational(str(a0)))) < 0:
                always += 1
            continue
        g = sp.gcd_list([t for t in cr if t != 0])
        for r in sp.Poly(g, A).real_roots() if sp.Poly(g, A).degree() > 0 else []:
            if 0 < r < sp.Rational(1, 2) and sgn(sp.expand(dot(N[i], N[j]).subs(A, r))) < 0:
                special[r] += 1
    best = always + (max(special.values()) if special else 0)
    print('14-VIII region 3: %d faces; antiparallel face pairs for every a: %d; extra pairs at single values of a in (0, 1/2): %s; '
          'most pairs at any one a: %d (row 75 needs 7)' % (len(N), always, dict((str(k), v) for k, v in special.items()), best))

def main():
    L = {}
    for i in LEADS:
        A = lead(i)
        fs, deg, code = row(*A)
        so = sym_order(A)
        L[i] = (A, fs, deg, code)
        print('lead row %d: %s, %s; F=%d V=%d; row %s; exact symmetry order %d; %s' % (
            i, caps[i]['solid'], caps[i]['label'], len(A[1]), len(A[0]), code, so, describe(A)))
    if MODE in ('extras', 'all'):
        if not x12_family(L):
            print('FINAL FAIL (12-X controls)'); return
        region3_antiparallel()
    ok = controls(L)
    cands = []
    if MODE in ('builds', 'all'):
        cands += builds_members()
    if MODE in ('extras', 'all'):
        cands += load_extras()
    hits = []
    for name, P in cands:
        try:
            if isinstance(P, tuple) and P[0] == 'halfspaces':
                P = halfspace_cell(P[1])
            P = to_fr(list(dict.fromkeys(P)))
            B = hull(P)
        except Exception as ex:
            print('%-58s ERROR %s' % (name, ex)); ok = False; continue
        fs, deg, code = row(*B)
        same = [i for i in LEADS if L[i][1] == fs and L[i][2] == deg]
        res = []
        for i in same:
            ci, si = compare(L[i][0], B)
            extra = ''
            if ci:
                extra = '; candidate: ' + describe(B)
                pc, cl = parallel_classes(B)
                big = [c for c in cl if len(c) == pc[0]]
                extra += '; its largest parallel edge class (%d edges) can go to parallel edges of the lead: %s' % (
                    pc[0], any(forced_parallel_ok(L[i][0], B, c) for c in big))
            res.append('lead %d: combinatorially isomorphic %s, similar %s%s' % (i, ci, si, extra))
            hits.append((name, i, ci, si))
        print('%-58s F=%d V=%d %s%s' % (name, len(B[1]), len(B[0]), code, ('\n    <- ' + '\n    <- '.join(res)) if res else ''))
    print('same face-vertex row as a lead:', [(h[0], h[1]) for h in hits])
    print('combinatorially isomorphic:', [(h[0], h[1]) for h in hits if h[2]])
    print('similar (lead = known solid):', [(h[0], h[1]) for h in hits if h[3]])
    print('FINAL ok' if ok and not any(h[3] for h in hits) else ('FINAL: SIMILAR SOLID FOUND' if any(h[3] for h in hits) else 'FINAL FAIL'))

main()
