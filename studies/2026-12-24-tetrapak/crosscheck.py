"""Independent second implementation of the corona search, for tetrapak
complexes only.  It shares no search code with tp_complex.Search: copies are
sets of whole tetrapak cells (corner 4-tuples), overlap is a test on cells, and
"face to face" is decided from half-spaces with rational arithmetic (the
intersection of two copies must be empty or the corner set of a face of both).
It also localises the obstruction: which corner or edge of the tile cannot be
surrounded."""
import sys, json, time
sys.path.insert(0, sys.argv[1])
from itertools import combinations, product
from tp_core import *
from tp_complex import OH, act, is_bcc, _corners

def reflect(v, a, b, c):
    n = primitive(cross(sub(b, a), sub(c, a)))
    q, r = divmod(2*dot(n, sub(v, a)), dot(n, n)); assert r == 0
    return sub(v, tuple(q*x for x in n))
def neighbours(cell):
    return [tuple(sorted([w for w in cell if w != v] + [reflect(v, *[w for w in cell if w != v])])) for v in cell]

def faces_of(Q):
    fs = set(frozenset(f) for f in Q.F)
    for a, b in combinations(Q.F, 2):
        c = frozenset(a) & frozenset(b)
        if len(c) == 2: fs.add(c)
    for v in Q.V: fs.add(frozenset([v]))
    return fs

def corners_int(bounds):
    """Corners of the intersection of half-spaces n.x <= h (integer data), by
    Cramer's rule in integers.  None if some corner is not an integer point."""
    res = set()
    for (a, h), (b, k), (c, m) in combinations(bounds, 3):
        den = det3(a, b, c)
        if den == 0: continue
        num = tuple(h*x + k*y + m*z for x, y, z in zip(cross(b, c), cross(c, a), cross(a, b)))
        if den < 0: den = -den; num = tuple(-x for x in num)
        if all(dot(n, num) <= lev*den for n, lev in bounds):
            if any(x % den for x in num): return None
            res.add(tuple(x // den for x in num))
    return frozenset(res)

class Corona2:
    def __init__(self, cells):
        self.cells = [tuple(sorted(tuple(v) for v in c)) for c in cells]
        self.P = Poly(sorted(set(v for c in self.cells for v in c)))
        self.orient = {}
        for g in OH:
            cs = tuple(sorted(tuple(sorted(act(g, v) for v in c)) for c in self.cells))
            self.orient.setdefault(cs, g)
        self.orient = list(self.orient)       # distinct images, some equal up to translation
        self.nodes = 0; self.cache = {}; self.cov = {}; self.cc = {}
    def copies_covering(self, cell):
        if cell in self.cov: return self.cov[cell]
        out = set()
        for cs in self.orient:
            for b in cs:
                t = sub(cell[0], b[0])
                if tuple(add(v, t) for v in b) == cell:
                    out.add(tuple(sorted(tuple(add(v, t) for v in c) for c in cs)))
        self.cov[cell] = sorted(out)
        return self.cov[cell]
    def compatible(self, A, B):
        key = (A[0], B[0])
        if key not in self.cc: self.cc[key] = self._compatible(A, B)
        return self.cc[key]
    def _compatible(self, A, B):
        if set(A[0]) & set(B[0]): return False
        X = corners_int(list(A[1].planes) + list(B[1].planes))
        if X is None: return False            # a corner of the intersection is not integral
        if not X: return True
        return X in A[2] and X in B[2]
    def make(self, cs):
        if cs not in self.cache:
            Q = Poly(sorted(set(v for c in cs for v in c)))
            self.cache[cs] = (cs, Q, faces_of(Q))
        return self.cache[cs]
    def run(self, targets):
        # nearest to the tile first (squared distance of 4 x centroid from the tile's corners' mean)
        m = [sum(v[i] for v in self.P.V) for i in range(3)]; n = len(self.P.V)
        self.targets = sorted(targets, key=lambda c: (sum((n*sum(v[i] for v in c) - 4*m[i])**2 for i in range(3)), c))
        self.placed = [self.make(tuple(self.cells))]
        return self.rec()
    def rec(self):
        self.nodes += 1
        covered = set(c for A in self.placed for c in A[0])
        t = next((c for c in self.targets if c not in covered), None)
        if t is None: return True
        for cs in self.copies_covering(t):
            A = self.make(cs)
            if all(self.compatible(A, B) for B in self.placed):
                self.placed.append(A)
                if self.rec(): return True
                self.placed.pop()
        return False

def cells_touching(points, own):
    """All tetrapak cells of the tiling having a corner among the given points."""
    pts = set(points); seen = set(own); todo = list(own); out = set()
    while todo:
        c = todo.pop()
        for d in neighbours(c):
            if d in seen: continue
            # grow only through cells near the tile
            if any(d2(v, p) <= 16 for v in d for p in pts):
                seen.add(d); todo.append(d)
                if any(v in pts for v in d): out.add(d)
    return sorted(out)

if __name__ == "__main__":
    cells = json.loads(sys.argv[2])
    C = Corona2(cells)
    P = C.P
    own = set(C.cells)
    allv = sorted(set(v for c in C.cells for v in c))
    t0 = time.time()
    full = cells_touching(allv, own)
    C.nodes = 0
    print("tile corners", P.V)
    print("whole first corona (%d cells to cover): exists = %s, nodes %d, t=%.0f s" % (len(full), C.run(full), C.nodes, time.time()-t0), flush=True)
    for v in P.V:
        C.nodes = 0
        tg = cells_touching([v], own)
        print("  around corner", v, "(%d cells): %s, nodes %d" % (len(tg), C.run(tg), C.nodes), flush=True)
    for i, j, f, g in P.E:
        a, b = P.V[i], P.V[j]
        on = [v for v in allv if cross(sub(v, a), sub(b, a)) == (0, 0, 0)]
        C.nodes = 0
        tg = cells_touching(on, own)
        print("  around edge", a, b, "(%d cells): %s, nodes %d" % (len(tg), C.run(tg), C.nodes), flush=True)
