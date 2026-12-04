#!/usr/bin/env python3
"""Gap R14 / L4: certify, with Arb ball arithmetic, a sign change of t1 - 1 along a two-orbit Ih family of fair dice
(one axis orbit X at depth 1 and a 60-face orbit at depth d on a mirror arc a -> b, direction v(s) = (1 - s) a + s b).

For an interval S = [s_a, s_b] (split into pieces) and a depth box D, with the combinatorial type fixed from the screen:
  (1) type: every listed corner (three planes) has every other plane strictly beyond it, for all (s, d) in each piece x D
      (so the corners and faces are those listed: each listed corner stays a vertex and the listed edge graph closes up);
  (2) Krawczyk (1969): for each piece, K = m - Y F(S, m) + (1 - Y F'(S, D)) (D - m) lies inside D, where F(s, d) =
      solid angle of one moving face - 4 pi / N (Van Oosterom and Strackee 1983, fan from an interior point of the face);
      so for every s in S there is exactly one fair depth d(s) in D, and d(s) is continuous;
  (3) t1 at s_a and at s_b (exact rational s; d(s) enclosed by interval Newton) with O and rTI exact in Q(sqrt5):
      t1(s_a) - 1 and t1(s_b) - 1 of opposite certified signs.
Then t1(s, d(s)) is continuous on S and equals 1 at some s* in (s_a, s_b): the fair die at s* holds O and touches rTI from
inside, closing the loose step (intermediate value theorem). Every face of that die has solid angle exactly 4 pi / N (the
moving faces by F = 0, the axis faces because the 60 moving faces leave 4 pi - 60 * 4 pi / N to the |X| equal axis faces).
usage: certify.py FAMILY_KEY s_a s_b d_guess pieces"""
import sys, json, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
import flint
from flint import arb
flint.ctx.prec = 200
S5 = arb(5).sqrt()
PHI = (1 + S5) / 2

# ---------------- exact Ih in Q(sqrt5): elements (a, b) = a + b sqrt5
def qm(x, y): return (x[0] * y[0] + 5 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])
def qa(x, y): return (x[0] + y[0], x[1] + y[1])
Z, ONE, HALF = (Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(1, 2), Fr(0))
PHIq = (Fr(1, 2), Fr(1, 2))
def mmul(A, B): return tuple(tuple(qa(qa(qm(A[i][0], B[0][j]), qm(A[i][1], B[1][j])), qm(A[i][2], B[2][j])) for j in range(3)) for i in range(3))
def neg(x): return (-x[0], -x[1])
I3 = tuple(tuple(ONE if i == j else Z for j in range(3)) for i in range(3))
P3 = ((Z, Z, ONE), (ONE, Z, Z), (Z, ONE, Z))
R2 = ((neg(ONE), Z, Z), (Z, neg(ONE), Z), (Z, Z, ONE))
INV = tuple(tuple(neg(ONE) if i == j else Z for j in range(3)) for i in range(3))
# rotation by 72 degrees about a = (0, phi, 1): c I + (1/2)[a]x + (1 - c) a a^T / (phi + 2), c = (sqrt5 - 1)/4
c = (Fr(-1, 4), Fr(1, 4)); a = (Z, PHIq, ONE); onemc = qa(ONE, neg(c))
den = qa(PHIq, (Fr(2), Fr(0)))      # phi + 2
def qinv(x): n = x[0] * x[0] - 5 * x[1] * x[1]; return (x[0] / n, -x[1] / n)
f = qm(onemc, qinv(den))
cx = ((Z, neg(a[2]), a[1]), (a[2], Z, neg(a[0])), (neg(a[1]), a[0], Z))
R5 = tuple(tuple(qa(qa(c if i == j else Z, qm(HALF, cx[i][j])), qm(f, qm(a[i], a[j]))) for j in range(3)) for i in range(3))
G = [I3]; k = 0
while k < len(G):
    for g in (P3, R2, INV, R5):
        h = mmul(g, G[k])
        if h not in G: G.append(h)
    k += 1
assert len(G) == 120, len(G)
for g in G:   # exact orthogonality
    gt = tuple(tuple(g[j][i] for j in range(3)) for i in range(3))
    assert mmul(g, gt) == I3
def toarb(x): return arb(x[0].numerator) / x[0].denominator + arb(x[1].numerator) / x[1].denominator * S5
GA = [[[toarb(g[i][j]) for j in range(3)] for i in range(3)] for g in G]
GF = [np.array([[float(toarb(g[i][j]).mid()) for j in range(3)] for i in range(3)]) for g in G]

# ---------------- forward differentiation over arb (one variable: the depth d)
class AD:
    """forward differentiation over arb in two variables: g = (d/dd, d/ds)."""
    __slots__ = ("v", "g")
    def __init__(s, v, g=(0, 0)):
        s.v = v if isinstance(v, arb) else arb(v)
        s.g = tuple(x if isinstance(x, arb) else arb(x) for x in g)
    def __add__(s, o): o = o if isinstance(o, AD) else AD(o); return AD(s.v + o.v, (s.g[0] + o.g[0], s.g[1] + o.g[1]))
    __radd__ = __add__
    def __sub__(s, o): o = o if isinstance(o, AD) else AD(o); return AD(s.v - o.v, (s.g[0] - o.g[0], s.g[1] - o.g[1]))
    def __rsub__(s, o): return AD(o) - s
    def __neg__(s): return AD(-s.v, (-s.g[0], -s.g[1]))
    def __mul__(s, o):
        o = o if isinstance(o, AD) else AD(o)
        return AD(s.v * o.v, (s.v * o.g[0] + s.g[0] * o.v, s.v * o.g[1] + s.g[1] * o.v))
    __rmul__ = __mul__
    def __truediv__(s, o):
        o = o if isinstance(o, AD) else AD(o); q = o.v * o.v
        return AD(s.v / o.v, ((s.g[0] * o.v - s.v * o.g[0]) / q, (s.g[1] * o.v - s.v * o.g[1]) / q))
    def __rtruediv__(s, o): return AD(o) / s
    def sqrt(s): r = s.v.sqrt(); return AD(r, (s.g[0] / (2 * r), s.g[1] / (2 * r)))
def atan2(y, x):
    q = x.v * x.v + y.v * y.v
    return AD(arb.atan2(y.v, x.v), ((x.v * y.g[0] - y.v * x.g[0]) / q, (x.v * y.g[1] - y.v * x.g[1]) / q))
def dot(p, q): return p[0] * q[0] + p[1] * q[1] + p[2] * q[2]
def cross(p, q): return [p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]]
def unit(p): n = dot(p, p).sqrt(); return [x / n for x in p]

AXES = {"D12": (0, PHI, 1), "I20": (1, PHI * PHI, 0), "RT30": (0, 1, 0)}
AXF = {k: np.array([float(arb(x).mid()) if isinstance(x, arb) else float(x) for x in v]) for k, v in AXES.items()}
ARCS = {"D-I": ("D12", "I20"), "I-RT": ("I20", "RT30"), "D-RT": ("D12", "RT30")}

def qvec_apply(g, v): return tuple(qa(qa(qm(g[i][0], v[0]), qm(g[i][1], v[1])), qm(g[i][2], v[2])) for i in range(3))
AXQ = {"D12": (Z, PHIq, ONE), "I20": (ONE, qm(PHIq, PHIq), Z), "RT30": (Z, ONE, Z)}
ALLAX = []
for v in AXQ.values():
    for g in G:
        w = qvec_apply(g, v)
        if w not in ALLAX: ALLAX.append(w)
def qv_arb(v): return [toarb(x) for x in v]
def qv_float(v): return np.array([float(toarb(x).mid()) for x in v])

def orbit_idx(vf):
    out = []; reps = []
    for gi, g in enumerate(GF):
        w = g @ vf
        if not any(np.abs(w - x).max() < 1e-9 for x in out): out.append(w); reps.append(gi)
    return reps

class Family:
    def __init__(self, X, arc):
        self.X, self.arc = X, arc
        A, B = ARCS[arc]
        self.a = [arb(x) for x in AXES[A]]; self.b = [arb(x) for x in AXES[B]]
        self.af = AXF[A] / np.linalg.norm(AXF[A]); self.bf = AXF[B] / np.linalg.norm(AXF[B])
        xf = AXF[X] / np.linalg.norm(AXF[X])
        self.xreps = orbit_idx(xf)
        self.xu = [[dot([GA[gi][r][0], GA[gi][r][1], GA[gi][r][2]], unit([arb(t) for t in AXES[X]])) for r in range(3)] for gi in self.xreps]
        self.nx = len(self.xreps)
    def moving_dir(self, s):
        # v(s) = (1 - s) a/|a| + s b/|b|, as in the screen (s may be an AD variable)
        au, bu = unit(self.a), unit(self.b)
        return unit([(1 - s) * AD(p) + s * AD(q) for p, q in zip(au, bu)]) if isinstance(s, AD) else unit([(1 - s) * p + s * q for p, q in zip(au, bu)])
    def normals(self, s):
        v = self.moving_dir(s)
        if not hasattr(self, "mreps"):
            vf = np.array([float((x.v if isinstance(x, AD) else x).mid()) for x in v]); self.mreps = orbit_idx(vf)
        if isinstance(v[0], AD):
            mu = [[AD(GA[gi][r][0]) * v[0] + AD(GA[gi][r][1]) * v[1] + AD(GA[gi][r][2]) * v[2] for r in range(3)] for gi in self.mreps]
            return [[AD(x) for x in u] for u in self.xu] + mu
        mu = [[GA[gi][r][0] * v[0] + GA[gi][r][1] * v[1] + GA[gi][r][2] * v[2] for r in range(3)] for gi in self.mreps]
        return self.xu + mu
    def float_combinatorics(self, s, d):
        U = np.array([[float(x.mid()) for x in u] for u in self.normals(arb(s))]); n = len(U)
        D = np.r_[np.ones(self.nx), np.full(n - self.nx, d)]
        V = HalfspaceIntersection(np.hstack([U, -D[:, None]]), np.zeros(3)).intersections
        tight = [tuple(np.where(np.abs(U @ v - D) < 1e-9)[0]) for v in V]
        specs = []
        for v, t in zip(V, tight):
            if len(t) == 3: specs.append(("tri", t)); continue
            # a corner of four or more planes: it must lie on a symmetry axis w and its planes must be one orbit of the
            # subgroup H fixing w (exactly); then the corner is the axis point on any of them, for every (s, d)
            c = v / np.linalg.norm(v)
            w = next(w for w in ALLAX if np.dot(qv_float(w) / np.linalg.norm(qv_float(w)), c) > 1 - 1e-9)
            H = [gi for gi, g in enumerate(G) if qvec_apply(g, w) == w]
            def img(gi, p):
                q = GF[gi] @ U[p]; return int(np.argmin(np.abs(U - q).max(axis=1)))
            orb = sorted({img(gi, t[0]) for gi in H})
            assert orb == sorted(t), "a corner of four or more planes that is not forced by symmetry"
            specs.append(("axis", t, w))
        tight = specs
        faces = []
        for i in range(n):
            cs = [k for k, t in enumerate(tight) if i in t[1]]
            P = V[cs]; cen = P.mean(0); e1 = P[0] - cen; e1 /= np.linalg.norm(e1); e2 = np.cross(U[i], e1)
            faces.append([cs[q] for q in np.argsort(np.arctan2((P - cen) @ e2, (P - cen) @ e1))])
        return tight, faces, n
    def corners(self, U, Dd, tight):
        out = []
        for spec in tight:
            if spec[0] == "axis":
                t, w = spec[1], qv_arb(spec[2]); i = t[0]
                if isinstance(U[i][0], AD): w = [AD(x) for x in w]
                lam = Dd[i] / dot(U[i], w)
                out.append([lam * x for x in w]); continue
            (i, j, k) = spec[1]
            M = [U[i], U[j], U[k]]; r = [Dd[i], Dd[j], Dd[k]]
            det = dot(M[0], cross(M[1], M[2]))
            c12, c20, c01 = cross(M[1], M[2]), cross(M[2], M[0]), cross(M[0], M[1])
            out.append([(r[0] * c12[t] + r[1] * c20[t] + r[2] * c01[t]) / det for t in range(3)])
        return out

def F_and_type(fam, S, Dbox, tight, faces, n, deriv=True):
    U = fam.normals(AD(S, (0, 1)))
    d = AD(Dbox, (1, 0))
    Dd = [AD(1)] * fam.nx + [d] * (n - fam.nx)
    Uad = U
    C = fam.corners(Uad, Dd, tight)
    # type: every other plane strictly beyond every corner
    ok = True
    for ci, (spec, x) in enumerate(zip(tight, C)):
        t = spec[1]
        for l in range(n):
            if l in t: continue
            sl = Dd[l] - dot(Uad[l], x)
            if not (sl.v > 0): ok = False; break
        if not ok: break
    # solid angle of the first moving face
    f = faces[fam.nx]
    P = [C[q] for q in f]
    cen = [sum((p[t] for p in P), AD(0)) / len(P) for t in range(3)]
    A = unit(cen); om = AD(0)
    for q in range(len(P)):
        Bv, Cv = unit(P[q]), unit(P[(q + 1) % len(P)])
        det = dot(A, cross(Bv, Cv))
        sg = 1 if det.v > 0 else (-1 if det.v < 0 else 0)
        if sg == 0: ok = False; sg = 1
        om = om + 2 * atan2(sg * det, 1 + dot(A, Bv) + dot(Bv, Cv) + dot(Cv, A))
    F = om - 4 * arb.pi() / n
    return F, ok, C

def krawczyk(fam, S, D, tight, faces, n):
    m = arb(D.mid()); sm = arb(S.mid())
    F0, ok0, _ = F_and_type(fam, sm, m, tight, faces, n)          # at the centre point
    FS, ok1, _ = F_and_type(fam, S, m, tight, faces, n)           # d/ds over the s-piece (centred form in s)
    FD, ok2, _ = F_and_type(fam, S, D, tight, faces, n)           # d/dd over the whole box
    FSm = F0.v + FS.g[1] * (S - sm)                               # encloses F(s, m) for all s in S (mean value)
    Y = 1 / float(F0.g[0].mid())
    K = m - Y * FSm + (1 - Y * FD.g[0]) * (D - m)
    inside = (K.lower() > D.lower()) and (K.upper() < D.upper())
    return bool(inside and ok1 and ok2), K, ok2

def newton_point(fam, s, d0, tight, faces, n):
    d = arb(d0)
    for _ in range(30):
        F, ok, _ = F_and_type(fam, s, d, tight, faces, n)
        d = arb((d - F.v / F.g[0]).mid())
    D = arb(d.mid(), 1e-30)
    ok, K, _ = krawczyk(fam, s, D, tight, faces, n)
    assert ok, "point Krawczyk failed"
    return K

def exact_station(name):
    st = json.load(open("data/stations.json"))
    E = st[name]["exact"]
    return [[arb(Fr(p[0]).numerator) / Fr(p[0]).denominator + arb(Fr(p[1]).numerator) / Fr(p[1]).denominator * S5 for p in v] for v in E]

def t1_enclosure(fam, s, Dd_box, tight, faces, n):
    O = exact_station("O"); R = exact_station("rTI")
    Rf = np.array([[float(x.mid()) for x in v] for v in R]); H = ConvexHull(Rf)
    facets = []
    for simp, eq in zip(H.simplices, H.equations):
        p, q, r = [R[i] for i in simp]
        nrm = cross([q[t] - p[t] for t in range(3)], [r[t] - p[t] for t in range(3)])
        h = dot(nrm, p)
        if float(h.mid()) < 0: nrm = [-x for x in nrm]; h = -h
        facets.append((nrm, h))
    U = fam.normals(s)
    Dd = [arb(1)] * fam.nx + [Dd_box] * (n - fam.nx)
    C = fam.corners(U, Dd, tight)
    s1 = [dot(U[i], o) / Dd[i] for o in O for i in range(n)]
    reach = [dot(nrm, x) / h for x in C for nrm, h in facets]
    def lower_of_max(xs):   # a certified lower bound of max(xs): the lower end of the element with the largest lower end
        return max(xs, key=lambda x: float(x.lower().mid())).lower()
    def upper_of_max(xs):   # a certified upper bound of max(xs), checked against every element
        u = max(xs, key=lambda x: float(x.upper().mid())).upper() + arb("1e-40")
        assert all(x < u for x in xs), "upper bound not certified"
        return u
    s1lo, s1hi = lower_of_max(s1), upper_of_max(s1)
    rlo, rhi = lower_of_max(reach), upper_of_max(reach)
    assert rlo > 0
    return s1lo * rlo, s1hi * rhi, s1lo, s1hi

def certify(X, arc, sa, sb, dg, pieces):
    fam = Family(X, arc)
    smid = float((sa + sb) / 2)
    tight, faces, n = fam.float_combinatorics(smid, dg)
    print(f"family {X} + 60 on {arc}: N = {n}, corners {len(tight)}, s in [{sa}, {sb}], {pieces} pieces", flush=True)
    # one depth box for the whole interval, from the depths at the two ends (point Krawczyk) widened by half their gap
    da = newton_point(fam, arb(sa.numerator) / sa.denominator, dg, tight, faces, n)
    db = newton_point(fam, arb(sb.numerator) / sb.denominator, dg, tight, faces, n)
    lo_, hi_ = min(float(da.mid()), float(db.mid())), max(float(da.mid()), float(db.mid()))
    gap = max(hi_ - lo_, 1e-9)
    Dbox = arb((lo_ + hi_) / 2, (hi_ - lo_) / 2 + 0.5 * gap)
    slope = (float(db.mid()) - float(da.mid())) / float(sb - sa)
    def piece(lo, hi, depth):
        S = arb((arb(lo.numerator) / lo.denominator + arb(hi.numerator) / hi.denominator) / 2, float(hi - lo) / 2 * 1.0000001)
        dm = float(da.mid()) + slope * float((lo + hi) / 2 - sa)        # centre of the box (linear guess; the box is checked)
        Dk = arb(dm, 3 * abs(slope) * float(hi - lo) + 1e-7)
        ok, K, typ = krawczyk(fam, S, Dk, tight, faces, n)
        if ok or depth >= 6: return [(lo, hi, Dk, K, ok)]
        mid = (lo + hi) / 2
        return piece(lo, mid, depth + 1) + piece(mid, hi, depth + 1)
    plist = []
    for k in range(pieces):
        plist += piece(sa + (sb - sa) * k / pieces, sa + (sb - sa) * (k + 1) / pieces, 0)
    allok = all(p_[4] for p_ in plist)
    # chaining: each piece's K (holding its roots, also at the shared end) lies inside the next piece's box, and back
    chain = all(a_[3].lower() > b_[2].lower() and a_[3].upper() < b_[2].upper() and b_[3].lower() > a_[2].lower() and b_[3].upper() < a_[2].upper()
                for a_, b_ in zip(plist, plist[1:]))
    print(f"  pieces {len(plist)} (after splitting), Krawczyk on all: {allok}, chained: {chain}", flush=True)
    allok = allok and chain
    boxes = [p_[2] for p_ in plist]
    Dbox = boxes[0]
    res = {"family": f"{X} + 60 on {arc}", "N": n, "corners": len(tight), "s_a": str(sa), "s_b": str(sb), "pieces": pieces,
           "depth_box": str(Dbox), "krawczyk_all_pieces": allok}
    for lab, s in (("a", sa), ("b", sb)):
        sarb = arb(s.numerator) / s.denominator
        Dp = newton_point(fam, sarb, dg, tight, faces, n)
        Bx = boxes[0] if lab == "a" else boxes[-1]
        assert Dp.lower() > Bx.lower() and Dp.upper() < Bx.upper(), "end depth not in its piece's box"
        tlo, thi, s1lo, s1hi = t1_enclosure(fam, sarb, Dp, tight, faces, n)
        res[f"t1_{lab}"] = [str(tlo), str(thi)]; res[f"depth_{lab}"] = str(Dp); res[f"s1_{lab}"] = [str(s1lo), str(s1hi)]
        res[f"_t1_{lab}"] = (tlo > 1, thi < 1)
        print(f"  s_{lab} = {s}: depth {Dp}, s1 in [{s1lo}, {s1hi}], t1 in [{tlo}, {thi}]", flush=True)
    sa_above, sa_below = res.pop("_t1_a"); sb_above, sb_below = res.pop("_t1_b")
    res["t1_a_above_1"], res["t1_a_below_1"], res["t1_b_above_1"], res["t1_b_below_1"] = sa_above, sa_below, sb_above, sb_below
    res["sign_change_certified"] = bool(allok and ((sa_above and sb_below) or (sa_below and sb_above)))
    print("RESULT", json.dumps(res), flush=True)
    return res

if __name__ == "__main__":
    res = certify(sys.argv[1], sys.argv[2], Fr(sys.argv[3]), Fr(sys.argv[4]), float(sys.argv[5]), int(sys.argv[6]))
    out = "data/certify.json"
    try: allr = json.load(open(out))
    except Exception: allr = []
    allr.append(res); json.dump(allr, open(out, "w"), indent=1)
