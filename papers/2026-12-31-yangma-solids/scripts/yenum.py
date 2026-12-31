# Independent exact enumeration of convex unions of n <= NMAX yangmas joined face to face.
# Yangma: corners (0,0,0) (1,0,0) (0,1,0) (1,1,0) (0,0,1) (Liu Hui's third of the unit cube).
# Step 1 (lattice): every way of gluing a congruent copy across a whole face (all distance-preserving
#   vertex correspondences of the two faces, copy on the far side) is computed in exact rationals; we check
#   that every such copy has integer corners and is one of the 24 yangmas of a unit lattice cube.
# Step 2 (growth): clusters grow one piece at a time across a whole face of a piece already present.
#   Mode "complex": any two pieces meet in a common face of both (possibly empty) -- the kit's definition.
#   Mode "dissection": any two pieces only have disjoint interiors.
#   Pruning: the convex hull of a cluster lies inside the final solid, so its volume is at most NMAX/3
#   (volume from integer determinants over the hull triangles given by Qhull).
# Step 3: a cluster of n pieces is convex iff its exact hull has volume n/3 (checked with Fractions).
import itertools, sys, json, time, math
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull

def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))

def hull_exact(P):
    """facets (n, d, points on facet) of conv(P), outward normals, exact (ints or Fractions)."""
    P = list(dict.fromkeys(tuple(p) for p in P)); F = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        d = dot(n, a); s = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
        else: continue
        g = 0
        if all(isinstance(y, int) for y in n):
            for x in n: g = math.gcd(g, abs(x))
        if g > 1: n = tuple(x // g for x in n); d = d // g
        key = n
        if key not in F: F[key] = d
    out = []
    seen = []
    for n, d in F.items():
        on = frozenset(p for p in P if dot(n, p) == d)
        if any(on == o for o in seen): continue   # same plane found with a scaled normal (Fractions)
        seen.append(on); out.append((n, d, on))
    V = [p for p in P if sum(1 for n, d, on in out if p in on) >= 3]
    return V, out

def hull_volume_exact(V, facets):
    c = tuple(Fr(sum(p[i] for p in V), len(V)) for i in range(3)); tot = Fr(0)
    for n, d, on in facets:
        pts = [p for p in on if p in V]
        # fan-triangulate the facet polygon after ordering by angle (exact ordering by cross-product signs)
        o = pts[0]; rest = pts[1:]
        def cmpkey(p):
            return p
        # sort rest by angle around o inside the plane: use pairwise orientation (selection sort)
        order = [o]; rem = rest[:]
        # pick the start: a neighbour such that all others are on one side
        while rem:
            last = order[-1]
            for q in rem:
                if all(dot(n, cross(sub(q, last), sub(r, last))) >= 0 for r in pts if r != q and r != last):
                    order.append(q); rem.remove(q); break
            else:
                raise RuntimeError('ordering failed')
        for i in range(1, len(order) - 1):
            tot += abs(Fr(det3(sub(order[0], c), sub(order[i], c), sub(order[i+1], c)))) / 6
    return tot

PIECES = {"yangma": ((0,0,0), (1,0,0), (0,1,0), (1,1,0), (0,0,1)),
          "bienao": ((0,0,0), (1,0,0), (1,1,0), (1,1,1)),
          "qiandu": ((0,0,0), (1,0,0), (0,1,0), (0,0,1), (1,0,1), (0,1,1))}
PNAME = sys.argv[3] if (len(sys.argv) > 3 and sys.argv[0].endswith("yenum.py")) else "yangma"
Y = PIECES[PNAME]
NV = len(Y)
V6 = {"yangma": 2, "bienao": 1, "qiandu": 3}[PNAME]   # 6 x volume of one piece
G48 = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(g, v): return tuple(g[1][i] * v[g[0][i]] for i in range(3))

def normalise(P):
    lo = tuple(min(p[i] for p in P) for i in range(3))
    return tuple(sorted(sub(p, lo) for p in P)), lo

ORI = sorted({normalise([act(g, y) for y in Y])[0] for g in G48})
OIDX = {o: i for i, o in enumerate(ORI)}
FAC = []          # per orientation: list of (n, d, vertexset) of the yangma at the origin
for o in ORI:
    V, F = hull_exact(o); assert len(V) == NV; FAC.append(F)
EDG = []
for i, o in enumerate(ORI):
    E = set()
    for (n1, d1, a), (n2, d2, b) in itertools.combinations(FAC[i], 2):
        c = a & b
        if len(c) == 2: E.add(tuple(sorted(c)))
    EDG.append(sorted(E))

def verts(piece):
    o, t = piece; return [add(p, t) for p in ORI[o]]

def solve3(cols, rhs):
    D = det3(*cols); assert D != 0
    out = []
    for k in range(3):
        cc = list(cols); cc[k] = rhs; out.append(Fr(det3(*cc), D))
    return out

def gluings(o):
    """all copies of the yangma glued across a whole face of yangma ORI[o] at the origin; exact."""
    P = ORI[o]; res = set(); nonint = 0; total = 0
    yfac = FAC[OIDX[normalise(Y)[0]]] if False else hull_exact(Y)[1]
    def d2(a, b): return dot(sub(a, b), sub(a, b))
    for nF, dF, Fset in FAC[o]:
        Fl = sorted(Fset)
        for nG, dG, Gset in yfac:
            Gl = sorted(Gset)
            if len(Gl) != len(Fl): continue
            for perm in itertools.permutations(Fl):
                if any(d2(Gl[i], Gl[j]) != d2(perm[i], perm[j]) for i in range(len(Gl)) for j in range(i+1, len(Gl))): continue
                # three non-collinear vertices
                for i0, i1, i2 in itertools.combinations(range(len(Gl)), 3):
                    e1, e2 = sub(Gl[i1], Gl[i0]), sub(Gl[i2], Gl[i0])
                    if cross(e1, e2) != (0, 0, 0): break
                g0, e1, e2 = Gl[i0], sub(Gl[i1], Gl[i0]), sub(Gl[i2], Gl[i0]); N = cross(e1, e2)
                f0, f1, f2 = perm[i0], sub(perm[i1], perm[i0]), sub(perm[i2], perm[i0]); M = cross(f1, f2)
                coef = [solve3((e1, e2, N), sub(y, g0)) for y in Y]
                for s in (1, -1):
                    img = [tuple(f0[k] + a*f1[k] + b*f2[k] + s*c*M[k] for k in range(3)) for a, b, c in coef]
                    # isometry check
                    if any(d2(img[i], img[j]) != d2(Y[i], Y[j]) for i in range(NV) for j in range(i+1, NV)): continue
                    # far side: every image corner off the face plane lies strictly outside P
                    off = [dot(nF, p) - dF for p in img]
                    if not all(x >= 0 for x in off) or not any(x > 0 for x in off): continue
                    total += 1
                    if not all(x.denominator == 1 for p in img for x in p): nonint += 1; continue
                    imgi = [tuple(int(x) for x in p) for p in img]
                    no, lo = normalise(imgi)
                    res.add((OIDX[no], lo))
    return sorted(res), total, nonint

NB = []; GLUE_TOTAL = 0; GLUE_NONINT = 0
for o in range(len(ORI)):
    r, tot, ni = gluings(o); NB.append(r); GLUE_TOTAL += tot; GLUE_NONINT += ni

def sep_dirs(A, B, oa, ob):
    dirs = [n for n, d, s in FAC[oa]] + [n for n, d, s in FAC[ob]]
    ea = [sub(b, a) for a, b in EDG[oa]]; eb = [sub(b, a) for a, b in EDG[ob]]
    for u in ea:
        for v in eb:
            c = cross(u, v)
            if c != (0, 0, 0): dirs.append(c)
    return dirs

PAIR = {}
def inside(x, facs, t):
    return all(dot(n, x) <= d + dot(n, t) for n, d, s in facs)
def pair(oa, ob, delta):
    """(disjoint interiors, meet in a common face) for pieces (oa,0) and (ob,delta)"""
    key = (oa, ob, delta)
    if key in PAIR: return PAIR[key]
    if any(abs(x) >= 2 for x in delta): PAIR[key] = (True, True); return PAIR[key]
    A = verts((oa, (0,0,0))); B = verts((ob, delta))
    disj = False
    for n in sep_dirs(A, B, oa, ob):
        pa = [dot(n, p) for p in A]; pb = [dot(n, p) for p in B]
        if max(pa) <= min(pb) or max(pb) <= min(pa): disj = True; break
    if not disj: PAIR[key] = (False, False); return PAIR[key]
    FA = FAC[oa]; FB = [(n, d + dot(n, delta), frozenset(add(p, delta) for p in s)) for n, d, s in FAC[ob]]
    z = (0,0,0)
    def inA(x): return all(dot(n, x) <= d for n, d, s in FA)
    def inB(x): return all(dot(n, x) <= d for n, d, s in FB)
    SA = frozenset(p for p in A if inB(p)); SB = frozenset(p for p in B if inA(p))
    X = set(SA) | set(SB)
    EA = [(add(a, z), add(b, z)) for a, b in EDG[oa]]; EB = [(add(a, delta), add(b, delta)) for a, b in EDG[ob]]
    for edges, facs, inother in ((EA, FB, inB), (EB, FA, inA)):
        for p, q in edges:
            for n, d, s in facs:
                den = dot(n, sub(q, p))
                if den == 0: continue
                t = Fr(d - dot(n, p), den)
                if 0 <= t <= 1:
                    x = tuple(p[k] + t*(q[k]-p[k]) for k in range(3))
                    if inA(x) and inB(x): X.add(x)
    ok = (SA == SB)
    if ok and SA:
        for F, Vs in ((FA, A), (FB, B)):
            pl = [(n, d) for n, d, s in F if SA <= s]
            if not pl: ok = False; break
            on = frozenset(p for p in Vs if all(dot(n, p) == d for n, d in pl))
            if on != SA: ok = False; break
            if not all(all(dot(n, x) == d for n, d in pl) for x in X): ok = False; break
    elif ok and not SA:
        ok = not X
    PAIR[key] = (True, ok); return PAIR[key]

IMG = {}
for gi, g in enumerate(G48):
    for o in range(len(ORI)):
        no, lo = normalise([act(g, p) for p in ORI[o]]); IMG[gi, o] = (OIDX[no], lo)
def canon(C):
    best = None
    for gi, g in enumerate(G48):
        L = [(IMG[gi, o][0], add(act(g, t), IMG[gi, o][1])) for o, t in C]
        m = tuple(min(x[1][k] for x in L) for k in range(3))
        L = tuple(sorted((o, sub(t, m)) for o, t in L))
        if best is None or L < best: best = L
    return best

def hull6(points):
    P = np.array(sorted(points))
    try: h = ConvexHull(P)
    except Exception: return 0
    c = P[h.vertices[0]]; tot = 0
    for tri in h.simplices:
        a, b, cc = (tuple(int(x) for x in P[i] - c) for i in tri)
        tot += abs(det3(a, b, cc))
    return tot     # = 6 * volume

def shape_key(V):
    best = None
    for g in G48:
        k, _ = normalise([act(g, p) for p in V])
        if best is None or k < best: best = k
    return best
def rot_key(V):
    best = None
    for g in G48:
        p, s = g
        sign = s[0]*s[1]*s[2] * (1 if p in ((0,1,2), (1,2,0), (2,0,1)) else -1)
        if sign != 1: continue
        k, _ = normalise([act(g, q) for q in V])
        if best is None or k < best: best = k
    return best

WORKERS = 20
TBUDGET = 45
_MODE = None; _NMAX = None
def expand(C):
    new = set(); mode, NMAX = _MODE, _NMAX
    pts = set(p for c in C for p in verts(c)); Cs = set(C)
    for o, t in C:
        for o2, lo in NB[o]:
            d = (o2, add(t, lo))
            if d in Cs: continue
            good = True
            for a in C:
                dj, cf = pair(a[0], o2, sub(d[1], a[1]))
                if not dj or (mode == 'complex' and not cf): good = False; break
            if not good: continue
            if hull6(pts | set(verts(d))) > V6 * NMAX: continue
            new.add(canon(C + (d,)))
    return new

def run(NMAX, mode):
    lev = {canon([(0, (0,0,0))])}; out = {}; counts = []; start = 1
    ck = "ck_%s_%s_%d.json" % (PNAME, mode, NMAX)
    import os
    if os.path.exists(ck):
        J = json.load(open(ck)); start = J['n'] + 1; counts = [tuple(c) for c in J['counts']]
        lev = {tuple((o, tuple(t)) for o, t in C) for C in J['lev']}
        for n_, conv_ in J['out'].items():
            out[int(n_)] = {tuple(tuple(p) for p in json.loads(k)): [tuple((o, tuple(t)) for o, t in C) for C in v] for k, v in conv_.items()}
    t_start = time.time()
    for n in range(start, NMAX + 1):
        if time.time() - t_start > TBUDGET:
            print('checkpoint at level', n - 1, flush=True); return None, counts
        if n > 1:
            global _MODE, _NMAX
            _MODE, _NMAX = mode, NMAX
            L = sorted(lev)
            if len(L) > 200:
                import multiprocessing as mp
                with mp.get_context("fork").Pool(WORKERS) as pool:
                    parts = pool.map(expand, L, chunksize=max(1, len(L) // (8 * WORKERS)))
            else:
                parts = [expand(C) for C in L]
            lev = set().union(*parts) if parts else set()
        conv = {}
        for C in lev:
            pts = set(p for c in C for p in verts(c))
            if hull6(pts) != V6 * n: continue
            V, F = hull_exact(pts)
            assert hull_volume_exact(V, F) == Fr(V6 * n, 6)
            conv.setdefault(shape_key(V), []).append(C)
        counts.append((n, len(lev), len(conv)))
        out[n] = conv
        print(mode, n, 'clusters', len(lev), 'convex solids', len(conv), flush=True)
        json.dump({'n': n, 'counts': counts, 'lev': [list(C) for C in lev],
                   'out': {str(m): {json.dumps(k): v for k, v in cv.items()} for m, cv in out.items()}}, open(ck, 'w'))
    return out, counts

if __name__ == '__main__':
    NMAX = int(sys.argv[1]); mode = sys.argv[2]
    print('orientations in a unit cube', len(ORI))
    print('face gluings (all, over 24 orientations)', GLUE_TOTAL, 'with non-integer corners', GLUE_NONINT,
          'distinct neighbours per piece', sorted(set(len(x) for x in NB)))
    t0 = time.time(); out, counts = run(NMAX, mode)
    if out is None: sys.exit(3)
    res = []
    for n, conv in out.items():
        for k, Cs in conv.items():
            V, F = hull_exact(list(k))
            res.append({'n': n, 'corners': [list(p) for p in sorted(V)], 'nfaces': len(F),
                        'chiral': rot_key(V) != rot_key([(-x, y, z) for x, y, z in V]),
                        'decompositions': len(Cs), 'pieces': [[list(map(list, verts(c))) for c in Cs[0]]]})
    json.dump({'mode': mode, 'NMAX': NMAX, 'counts': counts, 'solids': res}, open("enum_%s_%s_%d.json" % (PNAME, mode, NMAX), 'w'))
    print('time', round(time.time() - t0, 1))
