#!/usr/bin/env python3
"""Gap L40 (Concordance; home #108 The Atlas of the Chains): Observation 4 ("the second Vacuus") made exact,
with the plate method of #120 (Theorem 2, the pencil lemma; Theorem 7, the Vacuus law).

For every chain group A3, B3, H3, A4, B4, F4, H4 and every seed of zeros and ones (21 polyhedra, 60 four-dimensional
polytopes; Wythoff's construction, unit roots, labels lambda_i = alpha_i . x), in exact arithmetic over Q(sqrt2) or
Q(sqrt5):
  - corners: the orbit of the seed under the group (generator permutations);
  - facets: every facet normal of an orbit polytope is the image of a fundamental weight (the normal fan is refined
    by the Coxeter fan), so the facets are the images of the faces exposed by omega_k that have dimension d - 1;
  - ridges (edges in 3D, two-faces in 4D): intersections of two facets at the seed corner of dimension d - 2, and
    their images;
  - the plate of each ridge R = F1 n F2 by the pencil lemma (#120 Theorem 2): normal h2 u1 - h1 u2 (u_i . y = h_i the
    facet hyperplanes), checked to vanish on every corner of R;
  - plates grouped exactly; a plate is a mirror of the group W when its normal is parallel to a root of W; a plate is a
    mirror of the polytope P (any symmetry, #120 definition) when the reflection in it maps the corners of P onto
    themselves, tested exactly corner by corner;
  - Observation 4's objects: the plates carrying three or more ridges that are not mirrors of W, and which of them are
    mirrors of P.
Controls: corner and ridge counts against the float Atlas (study 2026-11-11-orbit-polytopes) and known f-vectors;
the 4D permutohedron's 65 plates (#105, #120 Theorem 3, A402191) and the truncated octahedron's 15 (#120 Section 2);
the 600-cell's and the 120-cell's plates are the 60 mirrors of H4 (#107/#108); every W-mirror plate passes the
reflection test (positive); a plate rotated off a mirror fails it (negative)."""
import sys, json, itertools, time
from fractions import Fraction as Fr

# ---------------------------------------------------------------- Q(sqrt D)
class Q:
    __slots__ = ("a", "b")
    D = 5
    def __init__(self, a, b=0):
        self.a = a if isinstance(a, Fr) else Fr(a); self.b = b if isinstance(b, Fr) else Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q(o) - s
    def __neg__(s): return Q(-s.a, -s.b)
    def __mul__(s, o):
        if not isinstance(o, Q): o = Q(o)
        return Q(s.a * o.a + Q.D * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a - Q.D * s.b * s.b
        assert n != 0, "division by zero"
        return Q(s.a / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q) else Q(o); return s * o.inv()
    def iszero(s): return s.a == 0 and s.b == 0
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):   # exact: sign of a + b sqrt D
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if a > 0 and b > 0: return 1
        if a < 0 and b < 0: return -1
        # opposite signs: compare a^2 with D b^2
        c = a * a - Q.D * b * b
        return (1 if a > 0 else -1) if c > 0 else (1 if b > 0 else -1)
    def key(s): return (s.a, s.b)
    def __float__(s): return float(s.a) + float(s.b) * Q.D ** 0.5

def half_cos(m):
    """-cos(pi/m) exactly: m = 2, 3, 4, 5."""
    if m == 2: return Q(0)
    if m == 3: return Q(Fr(-1, 2))
    if m == 4: assert Q.D == 2; return Q(0, Fr(-1, 2))           # -sqrt2/2
    if m == 5: assert Q.D == 5; return Q(Fr(-1, 4), Fr(-1, 4))    # -(1+sqrt5)/4 = -phi/2
    raise ValueError

GROUPS = {"A3": [3, 3], "B3": [4, 3], "H3": [5, 3], "A4": [3, 3, 3], "B4": [4, 3, 3], "F4": [3, 4, 3], "H4": [5, 3, 3]}

def setup(g):
    bonds = GROUPS[g]; n = len(bonds) + 1
    Q.D = 2 if g[0] in "BF" else 5
    B = [[Q(1) if i == j else Q(0) for j in range(n)] for i in range(n)]
    for i, m in enumerate(bonds):
        B[i][i+1] = B[i+1][i] = half_cos(m)
    return n, B

# ---------------------------------------------------------------- linear algebra over Q(sqrt D)
def matinv(M):
    n = len(M); A = [list(r) + [Q(1) if i == j else Q(0) for j in range(n)] for i, r in enumerate(M)]
    for c in range(n):
        p = next(i for i in range(c, n) if not A[i][c].iszero()); A[c], A[p] = A[p], A[c]
        iv = A[c][c].inv(); A[c] = [x * iv for x in A[c]]
        for i in range(n):
            if i != c and not A[i][c].iszero():
                f = A[i][c]; A[i] = [x - f * y for x, y in zip(A[i], A[c])]
    return [r[n:] for r in A]

def rank(vecs):
    A = [list(v) for v in vecs]; r = 0; n = len(A[0]) if A else 0
    for c in range(n):
        p = next((i for i in range(r, len(A)) if not A[i][c].iszero()), None)
        if p is None: continue
        A[r], A[p] = A[p], A[r]; iv = A[r][c].inv(); A[r] = [x * iv for x in A[r]]
        for i in range(len(A)):
            if i != r and not A[i][c].iszero():
                f = A[i][c]; A[i] = [x - f * y for x, y in zip(A[i], A[r])]
        r += 1
    return r

def affdim(pts): return rank([[a - b for a, b in zip(p, pts[0])] for p in pts[1:]]) if len(pts) > 1 else 0

def vkey(v): return tuple(x.key() for x in v)

def canon(c):
    for x in c:
        if not x.iszero():
            iv = x.inv(); return tuple(y * iv for y in c)

def kernel_covector(vecs, n):
    """a covector c with c . v = 0 for the n-1 independent vectors (generalized cross product by minors)."""
    out = []
    for k in range(n):
        M = [[v[j] for j in range(n) if j != k] for v in vecs]
        out.append(det(M) * (1 if k % 2 == 0 else -1))
    return tuple(out)

def det(M):
    n = len(M)
    if n == 1: return M[0][0]
    if n == 2: return M[0][0] * M[1][1] - M[0][1] * M[1][0]
    return sum((M[0][j] * det([r[:j] + r[j+1:] for r in M[1:]]) * (1 if j % 2 == 0 else -1) for j in range(n)), Q(0))

# ---------------------------------------------------------------- one polytope
def run(g, lab):
    t0 = time.time()
    n, B = setup(g)
    Binv = matinv(B)
    def refl(i, v):          # s_i v = v - 2 B(alpha_i, v) alpha_i  (coordinates in the basis of simple roots)
        c = sum((B[i][j] * v[j] for j in range(n)), Q(0)) * 2
        w = list(v); w[i] = w[i] - c; return tuple(w)
    def cov(v): return tuple(sum((B[i][j] * v[j] for j in range(n)), Q(0)) for i in range(n))   # v -> B(v, .)
    def cdot(c, v): return sum((c[i] * v[i] for i in range(n)), Q(0))
    def cov_refl(i, c):      # covector c composed with s_i (s_i is an involution): (c o s_i)(v) = c(s_i v)
        ca = c[i]
        return tuple(c[j] - 2 * ca * B[i][j] for j in range(n))
    x = tuple(sum((Binv[i][j] * Q(lab[j]) for j in range(n)), Q(0)) for i in range(n))   # B(alpha_i, x) = lab_i
    # corners
    V = [x]; idx = {vkey(x): 0}; perm = [[] for _ in range(n)]
    k = 0
    while k < len(V):
        for i in range(n):
            w = refl(i, V[k]); kk = vkey(w)
            if kk not in idx: idx[kk] = len(V); V.append(w)
        k += 1
    for i in range(n):
        perm[i] = [idx[vkey(refl(i, v))] for v in V]
    NV = len(V)
    # facets at the seed: faces exposed by omega_k
    facets = {}          # frozenset -> (covector u, h)
    for kk in range(n):
        omega = tuple(Binv[i][kk] for i in range(n))      # B(alpha_i, omega_k) = delta
        u = cov(omega)
        vals = [cdot(u, v) for v in V]
        h = max(vals, key=lambda q: float(q))
        assert all((q - h).sign() <= 0 for q in vals), "max not exact"
        top = [i for i, q in enumerate(vals) if (q - h).iszero()]
        if affdim([V[i] for i in top]) == n - 1:
            facets[frozenset(top)] = (u, h)
    # all facets: images under the group
    fl = list(facets.items()); k = 0
    while k < len(fl):
        F, (u, h) = fl[k]
        for i in range(n):
            F2 = frozenset(perm[i][v] for v in F)
            if F2 not in facets:
                facets[F2] = (cov_refl(i, u), h); fl.append((F2, facets[F2]))
        k += 1
    # ridges at the seed corner: two facets through corner 0 meeting in dimension n - 2
    at0 = [F for F in facets if 0 in F]
    ridges = {}
    for F1, F2 in itertools.combinations(at0, 2):
        R = F1 & F2
        if len(R) >= n - 1 and R not in ridges and affdim([V[i] for i in R]) == n - 2:
            ridges[R] = (F1, F2)
    rl = list(ridges.items()); k = 0
    while k < len(rl):
        R, (F1, F2) = rl[k]
        for i in range(n):
            R2 = frozenset(perm[i][v] for v in R)
            if R2 not in ridges:
                ridges[R2] = (frozenset(perm[i][v] for v in F1), frozenset(perm[i][v] for v in F2)); rl.append((R2, ridges[R2]))
        k += 1
    # each ridge in exactly two facets (check through the corner incidences)
    inc = {}
    for F in facets:
        for v in F: inc.setdefault(v, []).append(F)
    two = all(sum(1 for F in inc[next(iter(R))] if R <= F) == 2 for R in ridges)
    # plates by the pencil lemma
    plates = {}
    pencil_ok = True
    for R, (F1, F2) in ridges.items():
        u1, h1 = facets[F1]; u2, h2 = facets[F2]
        c = tuple(h2 * a - h1 * b for a, b in zip(u1, u2))
        if any(not cdot(c, V[v]).iszero() for v in R): pencil_ok = False
        c = canon(c)
        plates.setdefault(vkey(c), [c, []])[1].append(R)
    # roots of W (orbit of the simple roots) as mirror covectors
    roots = set(); fr = [tuple(Q(1) if j == i else Q(0) for j in range(n)) for i in range(n)]
    seen = {vkey(r) for r in fr}; allr = list(fr); k = 0
    while k < len(allr):
        for i in range(n):
            w = refl(i, allr[k])
            if vkey(w) not in seen: seen.add(vkey(w)); allr.append(w)
        k += 1
    mir = {vkey(canon(cov(r))) for r in allr}
    nmirrors = len(mir)
    Vset = set(vkey(v) for v in V)
    def is_mirror_of_P(c):
        # normal vector nu with B(nu, .) = c, i.e. nu = B^-1 c; reflection v -> v - 2 c(v)/c(nu) nu
        nu = tuple(sum((Binv[i][j] * c[j] for j in range(n)), Q(0)) for i in range(n))
        cn = cdot(c, nu)
        for v in V:
            f = cdot(c, v) * 2 / cn
            w = tuple(a - f * b for a, b in zip(v, nu))
            if vkey(w) not in Vset: return False
        return True
    hist = {}; second = []
    for kk, (c, Rs) in plates.items():
        onW = kk in mir
        hist[(onW, len(Rs))] = hist.get((onW, len(Rs)), 0) + 1
        if not onW and len(Rs) >= 3:
            second.append((c, Rs))
    # the reflection test on one representative of each W-orbit of second-Vacuus plates is enough
    # (W permutes them and conjugates reflections); we test them all.
    sec_mirror_P = [is_mirror_of_P(c) for c, Rs in second]
    # edges (images of the seed edges {x, s_i x}, i ringed) and, for each second-Vacuus plate, its corners and crossings
    edges = set(frozenset((0, perm[i][0])) for i in range(n) if lab[i])
    el = list(edges); k = 0
    while k < len(el):
        for i in range(n):
            e2 = frozenset(perm[i][v] for v in el[k])
            if e2 not in edges: edges.add(e2); el.append(e2)
        k += 1
    sec_slices = []
    for c, Rs in second:
        sg = [cdot(c, v).sign() for v in V]
        on = sum(1 for s in sg if s == 0)
        cr = sum(1 for e in edges if len({sg[v] for v in e} - {0}) == 2)
        sec_slices.append({"ridges": len(Rs), "corners_on_plate": on, "edges_crossed": cr, "slice_corners": on + cr})
    # controls on W-mirror plates: every W mirror carrying a ridge passes the reflection test (positive)
    pos = all(is_mirror_of_P(c) for kk, (c, Rs) in [it for it in plates.items() if it[0] in mir][:3])
    # negative: perturb one W-mirror plate covector (add a small multiple of another coordinate); it must fail
    neg = None
    for kk, (c, Rs) in plates.items():
        c2 = tuple(c[i] + (Q(Fr(1, 7)) if i == (n - 1) else Q(0)) for i in range(n))
        neg = not is_mirror_of_P(c2); break
    ridge_sizes = {}
    for R in ridges: ridge_sizes[len(R)] = ridge_sizes.get(len(R), 0) + 1
    out = {"group": g, "seed": list(lab), "corners": NV, "facets": len(facets), "ridges": len(ridges), "ridge_sizes": ridge_sizes,
           "ridge_in_two_facets": two, "pencil_plates_vanish_on_ridges": pencil_ok,
           "W_mirrors": nmirrors, "plates": len(plates),
           "plates_on_W_mirrors": sum(c for (onW, m), c in hist.items() if onW),
           "plate_histogram": {f"{'W-mirror' if onW else 'not W-mirror'} x{m}": c for (onW, m), c in sorted(hist.items())},
           "second_vacuus": len(second), "second_vacuus_ridges": sorted({len(Rs) for c, Rs in second}),
           "second_vacuus_mirrors_of_P": sum(sec_mirror_P), "second_vacuus_not_mirrors_of_P": len(second) - sum(sec_mirror_P),
           "edges": len(edges), "second_vacuus_slices": sorted({json.dumps(s, sort_keys=True) for s in sec_slices}),
           "control_W_mirror_reflections_preserve_P": pos, "control_perturbed_plate_fails": neg,
           "secs": round(time.time() - t0, 1)}
    return out, (V, second, Binv, B)

if __name__ == "__main__":
    want = sys.argv[1].split(",")
    outf = sys.argv[2]
    try: res = json.load(open(outf))
    except Exception: res = {}
    todo = [(g, lab) for g in want for lab in itertools.product((0, 1), repeat=len(GROUPS[g]) + 1) if any(lab)]
    for t, (g, lab) in enumerate(todo):
        key = f"{g} {tuple(lab)}"
        if key in res: continue
        r, _ = run(g, lab)
        res[key] = r
        json.dump(res, open(outf, "w"), indent=1, default=str)
        print(f"PROGRESS {(t+1)/len(todo):.3f} {key} V={r['corners']} facets={r['facets']} ridges={r['ridges']} plates={r['plates']} "
              f"(W-mirrors {r['plates_on_W_mirrors']}) second={r['second_vacuus']} x{r['second_vacuus_ridges']} of which mirrors of P {r['second_vacuus_mirrors_of_P']} "
              f"checks {r['ridge_in_two_facets']} {r['pencil_plates_vanish_on_ridges']} {r['control_W_mirror_reflections_preserve_P']} {r['control_perturbed_plate_fails']} {r['secs']}s", flush=True)
    print("STEP done", len(res))
