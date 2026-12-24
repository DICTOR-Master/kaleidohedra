"""Engine G: exact corona and periodic-tiling search for ANY convex polyhedron
with integer corners, without a background complex.  Copies are produced only
by gluing across whole facets (every facet congruence, reflections included),
as exact rational isometries.  A congruence between facets whose planes have
normals of incommensurable length would need an irrational isometry; such a
case is reported (NotRational) and left undecided by this engine.

corona(P, layers): place copies until every facet that touches the core (the
base tile; with more layers also the tiles touching it) has a neighbour, all
copies pairwise meeting in nothing or in a whole common face.  Exhaustive: if
it fails with layers = 1, P has no face-to-face tiling at all.
periodic(P): reads translations off a patch, then checks the periodic tiling
completely (verify_tiles)."""
from fractions import Fraction as Fr
from itertools import combinations, product
from math import isqrt, lcm
from tp_core import Poly, sub, add, dot, cross, det3
from tp_complex import Reducer

class NotRational(Exception): pass

def mat_inv(A):
    d = det3(*A)
    c = [cross(A[1], A[2]), cross(A[2], A[0]), cross(A[0], A[1])]
    return tuple(tuple(Fr(c[j][i], d) for j in range(3)) for i in range(3))
def mat_mul(A, B): return tuple(tuple(sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def mat_vec(A, v): return tuple(sum(A[i][k]*v[k] for k in range(3)) for i in range(3))
def compose(f, g):           # f after g
    return (mat_mul(f[0], g[0]), add(mat_vec(f[0], g[1]), f[1]))
def apply(f, v): return add(mat_vec(f[0], v), f[1])
ID = (((Fr(1), Fr(0), Fr(0)), (Fr(0), Fr(1), Fr(0)), (Fr(0), Fr(0), Fr(1))), (Fr(0), Fr(0), Fr(0)))

class Generic:
    def __init__(self, pts):
        self.P = P = Poly(pts)
        self.nF = len(P.F)
        self.faces = set(frozenset(f) for f in P.Fi)
        for i, j, f, g in P.E: self.faces.add(frozenset((i, j)))
        for i in range(len(P.V)): self.faces.add(frozenset([i]))
        # gluing isometries: glue[f] = list of isometries Phi with Phi(P) the neighbour of P across facet f
        self.glue = {f: [] for f in range(self.nF)}
        self.irrational = False
        for (g, f), maps in P.congruences().items():
            nf, ng = P.planes[f][0], P.planes[g][0]
            num, den = dot(nf, nf), dot(ng, ng)        # |n_f|^2 / |n_g|^2 must be a rational square
            r = Fr(num, den)
            a, b = isqrt(r.numerator), isqrt(r.denominator)
            if a*a != r.numerator or b*b != r.denominator:
                self.irrational = True; continue
            ratio = Fr(a, b)
            for mp in maps:
                A = P.cyc[g]
                p0, p1, p2 = P.V[A[0]], P.V[A[1]], P.V[A[2]]
                q0, q1, q2 = P.V[mp[A[0]]], P.V[mp[A[1]]], P.V[mp[A[2]]]
                # columns: u1, u2, n_g  ->  u1', u2', -ratio * n_f   (other side of facet f)
                U = tuple(zip(sub(p1, p0), sub(p2, p0), ng))
                W = tuple(zip(sub(q1, q0), sub(q2, q0), tuple(-ratio*x for x in nf)))
                M = mat_mul(W, mat_inv(U))
                assert mat_mul(M, tuple(zip(*M))) == ID[0], "not an isometry"
                t = sub(q0, mat_vec(M, p0))
                phi = (M, t)
                assert all(apply(phi, P.V[a]) == P.V[b] for a, b in mp.items())
                if phi not in self.glue[f]: self.glue[f].append(phi)
        self.nodes = 0

    def tile(self, iso):
        V = [apply(iso, v) for v in self.P.V]
        c = tuple(sum(v[i] for v in V)/len(V) for i in range(3))
        planes = []
        for f in self.P.Fi:
            a, b, d = V[f[0]], V[f[1]], V[f[2]]
            n = cross(sub(b, a), sub(d, a))
            if dot(n, sub(c, a)) > 0: n = tuple(-x for x in n)
            planes.append((n, dot(n, a)))
        lo = tuple(min(v[i] for v in V) for i in range(3)); hi = tuple(max(v[i] for v in V) for i in range(3))
        return {"iso": iso, "V": V, "idx": {v: i for i, v in enumerate(V)}, "planes": planes, "lo": lo, "hi": hi, "key": frozenset(V)}

    def contact(self, A, B):
        """None if incompatible; else (set of corner indices of A, of B) of the contact (possibly empty)."""
        if any(A["lo"][i] > B["hi"][i] or B["lo"][i] > A["hi"][i] for i in range(3)): return (frozenset(), frozenset())
        for n, h in A["planes"]:
            if all(dot(n, v) > h for v in B["V"]): return (frozenset(), frozenset())
        for n, h in B["planes"]:
            if all(dot(n, v) > h for v in A["V"]): return (frozenset(), frozenset())
        bounds = A["planes"] + B["planes"]
        X = set()
        for (a, h), (b, k), (c, m) in combinations(bounds, 3):
            den = det3(a, b, c)
            if den == 0: continue
            p = tuple((h*x + k*y + m*z)/den for x, y, z in zip(cross(b, c), cross(c, a), cross(a, b)))
            if all(dot(n, p) <= lev for n, lev in bounds): X.add(p)
        if not X: return (frozenset(), frozenset())
        if any(p not in A["idx"] or p not in B["idx"] for p in X): return None
        xa = frozenset(A["idx"][p] for p in X); xb = frozenset(B["idx"][p] for p in X)
        if xa not in self.faces or xb not in self.faces: return None
        return (xa, xb)

    def corona(self, layers=1, node_limit=None):
        self.nodes = 0; self.node_limit = node_limit
        self.placed = [self.tile(ID)]
        self.matched = {}            # (tile, facet) -> tile
        self.touch = {0: {0: frozenset(range(len(self.P.V)))}}   # touch[i][j] = corners of i in contact with j
        self.core = {0}
        for layer in range(layers):
            if not self.rec(): return False
            if layer + 1 < layers:
                self.core = set(i for i in range(len(self.placed)) if self.touch[i].get(0) or i == 0) if layer == 0 else \
                            set(i for i in range(len(self.placed)) if any(self.touch[i].get(j) for j in self.core) or i in self.core)
        return True

    def open_facet(self):
        best = None
        for i, A in enumerate(self.placed):
            near = set()
            for j in self.core:
                near |= self.touch[i].get(j, frozenset())
            if i in self.core: near = set(range(len(self.P.V)))
            if not near: continue
            for f in range(self.nF):
                if (i, f) in self.matched: continue
                if near & set(self.P.Fi[f]): return (i, f)
        return None

    def rec(self):
        self.nodes += 1
        if self.node_limit and self.nodes > self.node_limit: raise TimeoutError
        of = self.open_facet()
        if of is None: return True
        i, f = of
        A = self.placed[i]
        seen = set()
        for phi in self.glue[f]:
            N = self.tile(compose(A["iso"], phi))
            if N["key"] in seen: continue
            seen.add(N["key"])
            n = len(self.placed); tc = {}; ok = True; newmatch = []
            for j, B in enumerate(self.placed):
                c = self.contact(N, B)
                if c is None: ok = False; break
                if c[0]:
                    tc[j] = c
                    for ff in range(self.nF):
                        if c[1] == frozenset(self.P.Fi[ff]):
                            if (j, ff) in self.matched: ok = False
                            for gg in range(self.nF):
                                if c[0] == frozenset(self.P.Fi[gg]): newmatch.append(((j, ff), (n, gg)))
                    if not ok: break
            if not ok: continue
            self.placed.append(N)
            self.touch[n] = {j: c[0] for j, c in tc.items()}
            for j, c in tc.items(): self.touch[j][n] = c[1]
            for a, b in newmatch: self.matched[a] = b[0]; self.matched[b] = a[0]
            if self.rec(): return True
            self.placed.pop(); del self.touch[n]
            for j in tc: del self.touch[j][n]
            for a, b in newmatch: del self.matched[a]; del self.matched[b]
        return False

def verify_tiles(tiles, lattice):
    """tiles: list of corner lists (integer points) of congruent convex polyhedra;
    lattice: three integer vectors.  Checks exactly that the tiles and all their
    lattice translates form a face-to-face tiling: volumes add up to the
    covolume, and any two different copies meet in nothing or in a whole face of
    both (so interiors are disjoint and, by volume, space is covered)."""
    T = []
    for pts in tiles:
        Q = Poly(pts)
        assert len(Q.V) == len(pts)
        faces = set(frozenset(f) for f in Q.F)
        for a, b in combinations(Q.F, 2):
            c = frozenset(a) & frozenset(b)
            if len(c) == 2: faces.add(c)
        for v in Q.V: faces.add(frozenset([v]))
        T.append((Q, faces))
    vols = set(Q.volume6() for Q, _ in T); assert len(vols) == 1
    shapes = set(tuple(sorted(dot(sub(a, b), sub(a, b)) for a, b in combinations(Q.V, 2))) for Q, _ in T); assert len(shapes) == 1
    a, b, c = lattice
    assert len(T)*vols.pop() == 6*abs(det3(a, b, c)), "volume count"
    allv = [v for Q, _ in T for v in Q.V]
    D = sum(max(v[i] for v in allv) - min(v[i] for v in allv) for i in range(3)) + 1
    d = det3(a, b, c)
    R = [int(Fr(sum(abs(x) for x in r)*D, abs(d))) + 1 for r in (cross(b, c), cross(c, a), cross(a, b))]
    counts = {1: 0, 2: 0, 3: 0}
    for i, (Q1, F1) in enumerate(T):
        lo1 = [min(v[k] for v in Q1.V) for k in range(3)]; hi1 = [max(v[k] for v in Q1.V) for k in range(3)]
        for j, (Q2, F2) in enumerate(T):
            lo2 = [min(v[k] for v in Q2.V) for k in range(3)]; hi2 = [max(v[k] for v in Q2.V) for k in range(3)]
            for ci in product(*(range(-r, r+1) for r in R)):
                if i == j and ci == (0, 0, 0): continue
                lam = tuple(ci[0]*a[k] + ci[1]*b[k] + ci[2]*c[k] for k in range(3))
                if any(lo2[k] + lam[k] > hi1[k] or hi2[k] + lam[k] < lo1[k] for k in range(3)): continue
                bounds = list(Q1.planes) + [(n, h + dot(n, lam)) for n, h in Q2.planes]
                X = set(); bad = False
                for (p, h), (q, k2), (r, m) in combinations(bounds, 3):
                    den = det3(p, q, r)
                    if den == 0: continue
                    num = tuple(h*x + k2*y + m*z for x, y, z in zip(cross(q, r), cross(r, p), cross(p, q)))
                    if den < 0: den = -den; num = tuple(-x for x in num)
                    if all(dot(n, num) <= lev*den for n, lev in bounds):
                        assert not any(x % den for x in num), "contact with a non-integral corner"
                        X.add(tuple(x // den for x in num))
                if not X: continue
                X = frozenset(X)
                assert X in F1 and frozenset(sub(p, lam) for p in X) in F2, ("not face to face", i, j, lam)
                counts[min(len(X), 3)] += 1
    return {"corner": counts[1], "edge": counts[2], "facet": counts[3]}

def periodic(pts, layers=3, node_limit=200000):
    """Find and verify a periodic face-to-face tiling.  Returns dict or None."""
    G = Generic(pts)
    if not G.corona(layers, node_limit): return None
    P = G.P
    den = 1
    for A in G.placed:
        for v in A["V"]:
            for x in v: den = lcm(den, x.denominator)
    def shape(A):
        m = min(A["V"])
        return frozenset(sub(v, m) for v in A["V"]), tuple(int(x*den) for x in m)
    by = {}
    for A in G.placed:
        sh, m = shape(A); by.setdefault(sh, []).append(m)
    taus = set()
    for lst in by.values():
        for a in lst:
            for b in lst:
                t = sub(a, b)
                if t > (0, 0, 0): taus.add(t)
    taus = sorted(taus, key=lambda t: (dot(t, t), t))[:14]
    vol6 = P.volume6()*den**3
    cands = sorted((abs(det3(a, b, c)), (a, b, c)) for a, b, c in combinations(taus, 3) if det3(a, b, c) != 0)
    tried = 0
    for d, L in cands:
        if (6*d) % vol6: continue
        red = Reducer(L, 1)
        classes = {}
        for A in G.placed:
            sh, m = shape(A); key = (sh, red(m))
            classes.setdefault(key, A)
        if len(classes)*vol6 != 6*d: continue
        tiles = [[tuple(int(x*den) for x in v) for v in A["V"]] for A in classes.values()]
        tried += 1
        try:
            cnt = verify_tiles(tiles, L)
        except AssertionError:
            if tried > 40: break
            continue
        return {"scale": den, "lattice": L, "tiles": tiles, "copies": len(tiles), "contacts": cnt, "patch": len(G.placed)}
    return None
