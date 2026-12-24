"""Engine B: exact search inside the fixed simplicial complex K.

K is the tiling of space by the simplices cut out by the planes
    x_i = k   and   x_i +- x_j = 2k   (k any integer).
Its simplex ("atom") has corners (0,0,0),(0,0,1),(1,0,1),(1,1,1), volume 1/6.
Sommerville's No. 1 (the tetrapak, 4 atoms), No. 2 (2 atoms) and No. 3 (4 atoms)
in DICTO's Lean coordinates are unions of atoms.  The symmetry group G of K is
the 48 signed permutations with the translations (a,b,c), a = b = c mod 2.

A tile is a convex union of atoms.  Two aligned copies A, B (images under G)
with disjoint atom sets meet in conv(V(A) & V(B)), V = all corners of K in the
copy; so "A & B is a face of both" is a test on finite sets of integer points.
Everything is integer arithmetic.
"""
from itertools import permutations, product, combinations
from tp_core import Poly, sub, add, dot

A0 = ((0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 1, 1))
def _oh():
    out = []
    for p in permutations(range(3)):
        for s in product((1, -1), repeat=3):
            out.append((p, s))
    return out
OH = _oh()
def act(g, v):
    p, s = g
    return (s[0]*v[p[0]], s[1]*v[p[1]], s[2]*v[p[2]])
def inv(g):
    p, s = g
    q = [0]*3; t = [0]*3
    for i in range(3):
        q[p[i]] = i; t[p[i]] = s[i]
    return (tuple(q), tuple(t))
for g in OH:
    assert act(inv(g), act(g, (1, 2, 3))) == (1, 2, 3)
def is_bcc(t): return (t[0]-t[1]) % 2 == 0 and (t[1]-t[2]) % 2 == 0
def akey(vs): return (sum(v[0] for v in vs), sum(v[1] for v in vs), sum(v[2] for v in vs))

def atoms_in(poly):
    """All atoms of K inside the convex polyhedron (dict key -> corners).  Checks
    that the polyhedron is exactly a union of atoms (volume)."""
    xs = [v[0] for v in poly.V]; ys = [v[1] for v in poly.V]; zs = [v[2] for v in poly.V]
    res = {}
    base = [tuple(act(g, v) for v in A0) for g in OH]
    for t in product(range(min(xs)-2, max(xs)+3), range(min(ys)-2, max(ys)+3), range(min(zs)-2, max(zs)+3)):
        if not is_bcc(t): continue
        for b in base:
            vs = tuple(add(v, t) for v in b)
            if all(dot(n, v) <= h for (n, h) in poly.planes for v in vs):
                res[akey(vs)] = vs
    assert len(res) == poly.volume6(), ("not a union of atoms", len(res), poly.volume6())
    return res

class Tile:
    def __init__(self, pts):
        self.poly = P = Poly(pts)
        self.atoms = atoms_in(P)
        self.keys = sorted(self.atoms)
        self.V = sorted(set(v for vs in self.atoms.values() for v in vs))
        fs = [frozenset(v for v in self.V if dot(n, v) == h) for (n, h) in P.planes]
        faces = set(fs)
        for a, b in combinations(fs, 2):
            c = a & b
            if len(c) >= 2: faces.add(c)
        for v in P.V: faces.add(frozenset([v]))
        self.faces = faces
        # per point-group element: transformed keys and corners; distinct orientations only
        self.orient = []
        seen = set()
        for g in OH:
            gk = [act(g, k) for k in self.keys]
            # normal form up to translation
            m = min(gk)
            sig = frozenset(sub(k, m) for k in gk)
            # two images are the same orientation iff they differ by a translation of G
            q = tuple(x // 4 for x in m)
            sig = (sig, tuple(x % 4 for x in m), ((q[0]-q[1]) % 2, (q[1]-q[2]) % 2))
            if sig in seen: continue
            seen.add(sig)
            self.orient.append((g, inv(g), gk, [act(g, v) for v in self.V]))

    def aligned(self):
        """Is every facet congruence of the tile realised by exactly two elements
        of G (one on each side)?  Then every facet-to-facet neighbour of an aligned
        copy is aligned, so all tiles of a face-to-face tiling are aligned copies."""
        P = self.poly
        for (f, g), maps in P.congruences().items():
            for mp in maps:
                cnt = 0
                for h in OH:
                    v0 = P.cyc[f][0]
                    t = sub(P.V[mp[v0]], act(h, P.V[v0]))
                    if is_bcc(t) and all(add(act(h, P.V[a]), t) == P.V[b] for a, b in mp.items()):
                        cnt += 1
                if cnt != 2: return False
        return True

def hnf_lattices(m):
    """All sublattices of index m of the translation lattice of G, as three
    integer vectors.  Basis of the full lattice: (2,0,0), (0,2,0), (1,1,1)."""
    B = ((2, 0, 0), (0, 2, 0), (1, 1, 1))
    out = []
    for a in range(1, m+1):
        if m % a: continue
        for b in range(1, m//a+1):
            if (m//a) % b: continue
            c = m//a//b
            for d in range(a):
                for e in range(a):
                    for f in range(b):
                        # Hermite form: generators (a,0,0), (d,b,0), (e,f,c) in the basis B,
                        # d, e reduced modulo a and f modulo b; each sublattice once
                        vecs = []
                        for col in ((a, 0, 0), (d, b, 0), (e, f, c)):
                            vecs.append(tuple(sum(col[i]*B[i][j] for i in range(3)) for j in range(3)))
                        out.append(tuple(vecs))
    return out

class Reducer:
    """Reduction of integer vectors modulo the lattice spanned by three vectors
    (scaled by mult), via an integer triangular basis."""
    def __init__(self, vecs, mult=1):
        rows = [[mult*x for x in v] for v in vecs]
        # integer row reduction to upper triangular (Hermite form)
        for c in range(3):
            while True:
                nz = [r for r in range(c, 3) if rows[r][c] != 0]
                if len(nz) <= 1: break
                nz.sort(key=lambda r: abs(rows[r][c]))
                p = nz[0]
                for r in nz[1:]:
                    q = rows[r][c] // rows[p][c]
                    rows[r] = [x - q*y for x, y in zip(rows[r], rows[p])]
            nz = [r for r in range(c, 3) if rows[r][c] != 0]
            assert nz, "singular lattice"
            rows[c], rows[nz[0]] = rows[nz[0]], rows[c]
            if rows[c][c] < 0: rows[c] = [-x for x in rows[c]]
        self.rows = rows
    def __call__(self, v):
        v = list(v)
        for c in range(3):
            q = v[c] // self.rows[c][c]
            if q:
                r = self.rows[c]
                v[0] -= q*r[0]; v[1] -= q*r[1]; v[2] -= q*r[2]
        return tuple(v)

class Search:
    """Backtracking over aligned copies of a tile.
    torus mode (lattice given): tile space periodically, all contacts face to face.
    patch mode (targets given): cover every target atom by copies, pairwise face
    to face and without overlap; the base tile (identity) is placed first."""
    def __init__(self, tile, lattice=None, targets=None, node_limit=None, region=None):
        self.T = tile
        self.region = region      # if given: copies must lie inside this set of atoms; no base tile
        if lattice is not None:
            self.redA = Reducer(lattice, 4); self.redV = Reducer(lattice, 1)
        else:
            self.redA = self.redV = (lambda v: v)
        self.torus = lattice is not None
        self.targets = targets
        self.covered = {}
        self.vindex = {}
        self.placed = []
        self.nodes = 0
        self.node_limit = node_limit
        self.maxdepth = 0

    def try_place(self, o, t):
        g, gi, gk, gv = self.T.orient[o]
        t4 = (4*t[0], 4*t[1], 4*t[2])
        keys = [self.redA(add(k, t4)) for k in gk]
        if self.torus and len(set(keys)) != len(keys): return None
        cov = self.covered
        for k in keys:
            if k in cov: return None
        if self.region is not None:
            for k in keys:
                if k not in self.region: return None
        verts = [add(v, t) for v in gv]
        pid = len(self.placed)
        groups = {}
        vi = self.vindex
        rv = [self.redV(v) for v in verts]
        if self.torus:
            own = {}
            for v, r in zip(verts, rv):
                own.setdefault(r, []).append(v)
            for r, lst in own.items():
                if len(lst) > 1:
                    for v in lst:
                        for u in lst:
                            if u != v:
                                groups.setdefault((pid, sub(v, u)), []).append(v)
        for v, r in zip(verts, rv):
            for (q, u) in vi.get(r, ()):
                groups.setdefault((q, sub(v, u)), []).append(v)
        faces = self.T.faces
        for (q, lam), W in groups.items():
            if frozenset(act(gi, sub(w, t)) for w in W) not in faces: return None
            if q == pid:
                qgi, qt = gi, t
            else:
                qgi, qt = self.placed[q][1], self.placed[q][2]
            if frozenset(act(qgi, sub(sub(w, lam), qt)) for w in W) not in faces: return None
        # commit
        for k in keys: cov[k] = pid
        for v, r in zip(verts, rv): vi.setdefault(r, []).append((pid, v))
        self.placed.append((o, gi, t, keys, list(zip(verts, rv))))
        return pid

    def unplace(self):
        o, gi, t, keys, vr = self.placed.pop()
        for k in keys: del self.covered[k]
        for v, r in vr: self.vindex[r].pop()

    def candidates(self, a):
        """All placements (orientation, translation) covering atom key a."""
        out = []
        for o, (g, gi, gk, gv) in enumerate(self.T.orient):
            for k in gk:
                d = sub(a, k)
                if d[0] % 4 or d[1] % 4 or d[2] % 4: continue
                t = (d[0]//4, d[1]//4, d[2]//4)
                if is_bcc(t): out.append((o, t))
        return out

    def next_target(self):
        for a in self.order:
            if a not in self.covered: return a
        return None

    def run(self):
        if self.torus:
            # all atoms of one period: the 48 atoms at the origin, moved by one
            # representative of every translation class of G modulo the lattice
            R = self.redA.rows
            base = [akey(tuple(act(g, v) for v in A0)) for g in OH]
            reps = {(0, 0, 0)}; todo = [(0, 0, 0)]
            while todo:
                t = todo.pop()
                for d in ((2, 0, 0), (0, 2, 0), (1, 1, 1), (-2, 0, 0), (0, -2, 0), (-1, -1, -1)):
                    u = self.redV(add(t, d))
                    if u not in reps:
                        reps.add(u); todo.append(u)
            seen = set()
            for t in reps:
                t4 = (4*t[0], 4*t[1], 4*t[2])
                for b in base:
                    seen.add(self.redA(add(b, t4)))
            vol = abs(R[0][0]*R[1][1]*R[2][2])//64
            assert len(seen) == 6*vol, (len(seen), vol)
            self.order = sorted(seen, key=lambda k: (k[0]*k[0]+k[1]*k[1]+k[2]*k[2], k))
            if len(seen) % len(self.T.keys): return None
        else:
            self.order = list(self.targets)
        # base tile first: identity orientation is orient[0], translation 0
        if self.region is not None: return self.rec()
        if self.try_place(0, (0, 0, 0)) is None: return None
        ok = self.rec()
        return ok

    def rec(self):
        self.nodes += 1
        if self.node_limit and self.nodes > self.node_limit:
            raise TimeoutError
        a = self.next_target()
        if a is None: return True
        self.maxdepth = max(self.maxdepth, len(self.placed))
        for (o, t) in self.candidates(a):
            if self.try_place(o, t) is not None:
                if self.rec(): return True
                self.unplace()
        return False

    def solution(self):
        return [(self.T.orient[o][0], t) for (o, gi, t, keys, vr) in self.placed]

def corona_targets(tile, layers=1):
    """Atoms outside the base tile that touch it (share a corner of K), sorted;
    with layers = 2, also the atoms touching those."""
    own = set(tile.keys)
    base = [tuple(act(g, v) for v in A0) for g in OH]
    Vs = set(tile.V)
    res = {}
    for _ in range(layers):
        new = {}
        xs = [v[0] for v in Vs]; ys = [v[1] for v in Vs]; zs = [v[2] for v in Vs]
        for t in product(range(min(xs)-2, max(xs)+3), range(min(ys)-2, max(ys)+3), range(min(zs)-2, max(zs)+3)):
            if not is_bcc(t): continue
            for b in base:
                vs = tuple(add(v, t) for v in b)
                if any(v in Vs for v in vs):
                    k = akey(vs)
                    if k not in own: new[k] = vs
        res.update(new)
        Vs = Vs | set(v for vs in new.values() for v in vs)
    c = tile.poly.V
    cx = [sum(v[i] for v in c)*4 for i in range(3)]; n = len(c)
    return sorted(res, key=lambda k: (sum((k[i]*n - cx[i])**2 for i in range(3)), k))

def find_periodic(tile, max_index=64, node_limit=200000, verbose=False):
    """Search lattices of increasing index for a periodic face-to-face tiling.
    Returns (lattice, placements) or None."""
    na = len(tile.keys)
    for m in range(1, max_index+1):
        if (24*m) % na: continue
        for L in hnf_lattices(m):
            s = Search(tile, lattice=L, node_limit=node_limit)
            try:
                ok = s.run()
            except TimeoutError:
                if verbose: print("   limit hit at lattice", L)
                continue
            if ok: return (L, s.solution(), m)
    return None

def corona_exists(tile, layers=1, node_limit=None):
    s = Search(tile, targets=corona_targets(tile, layers), node_limit=node_limit)
    ok = s.run()
    return ok, s


# ---------------------------------------------------------------- independent check
from fractions import Fraction as Fr
from tp_core import cross, det3

def _corners(bounds):
    res = set()
    for (a, h), (b, k), (c, m) in combinations(bounds, 3):
        den = det3(a, b, c)
        if den == 0: continue
        p = tuple(Fr(h*x + k*y + m*z, den) for x, y, z in zip(cross(b, c), cross(c, a), cross(a, b)))
        if all(dot(n, p) <= lev for n, lev in bounds): res.add(p)
    return res

def verify_periodic(pts, lattice, placements):
    """Independent exact check of a periodic face-to-face tiling, by half-spaces
    only (no use of the complex K): every tile is a congruent copy; the copies
    number covolume / volume; any two different copies (all lattice translates)
    meet in the empty set or in a whole face of both.  Returns the number of
    touching pairs checked, by dimension of contact."""
    P = Poly(pts)
    tiles = []
    for g, t in placements:
        Q = Poly([add(act(g, v), t) for v in P.V])
        assert Q.volume6() == P.volume6()
        faces = set(frozenset(f) for f in Q.F)
        for a, b in combinations(Q.F, 2):
            c = frozenset(a) & frozenset(b)
            if len(c) == 2: faces.add(c)
        for v in Q.V: faces.add(frozenset([v]))
        tiles.append((Q, faces))
    a, b, c = lattice
    covol6 = 6*abs(det3(a, b, c))
    assert len(tiles)*P.volume6() == covol6, "volume count"
    # range of lattice coefficients that can bring two tiles into contact
    allv = [v for Q, _ in tiles for v in Q.V]
    D = sum(max(v[i] for v in allv) - min(v[i] for v in allv) for i in range(3)) + 1
    d = det3(a, b, c)
    invrows = [cross(b, c), cross(c, a), cross(a, b)]
    R = [int(Fr(sum(abs(x) for x in r)*D, abs(d))) + 1 for r in invrows]
    counts = {0: 0, 1: 0, 2: 0}
    for i, (Q1, F1) in enumerate(tiles):
        b1 = Q1.planes
        lo1 = [min(v[k] for v in Q1.V) for k in range(3)]; hi1 = [max(v[k] for v in Q1.V) for k in range(3)]
        for j, (Q2, F2) in enumerate(tiles):
            for ci in product(*(range(-r, r+1) for r in R)):
                if i == j and ci == (0, 0, 0): continue
                lam = tuple(ci[0]*a[k] + ci[1]*b[k] + ci[2]*c[k] for k in range(3))
                if any(min(v[k] for v in Q2.V) + lam[k] > hi1[k] or max(v[k] for v in Q2.V) + lam[k] < lo1[k] for k in range(3)):
                    continue
                b2 = [(n, h + dot(n, lam)) for n, h in Q2.planes]
                X = _corners(list(b1) + b2)
                if not X: continue
                X1 = frozenset(tuple(int(x) for x in p) for p in X if all(x.denominator == 1 for x in p))
                assert len(X1) == len(X), "contact with a non-integral corner"
                assert X1 in F1, ("not a face of the first tile", i, j, lam)
                assert frozenset(sub(p, lam) for p in X1) in F2, ("not a face of the second tile", i, j, lam)
                counts[min(len(X1), 3) - 1] += 1
    return counts


def dissect(region_pts, tet_pts, node_limit=2000000):
    """Face-to-face dissection of a convex union of atoms into aligned copies of a
    tetrahedron (itself a union of atoms).  Returns placements or None."""
    Rg = Tile(region_pts); T = Tile(tet_pts)
    if len(Rg.keys) % len(T.keys): return None
    s = Search(T, targets=sorted(Rg.keys), region=set(Rg.keys), node_limit=node_limit)
    return s.solution() if s.run() else None
