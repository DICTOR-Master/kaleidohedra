"""Fable areas 2-7 (29 Dec 2026): exact tools shared by the fa_*.py scripts. Convex polytopes from rational half-spaces
(a.x <= d): corners by triple-plane intersection, faces, edges, degrees, Goldberg-style rows; all isometries between two
polytopes for a rational quadratic form (frame matching). Fractions only. With Claude (Anthropic)."""
from fractions import Fraction as Fr
import itertools
def F(x): return x if isinstance(x, Fr) else Fr(x)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def solve3(A, b):
    D = det3(*A)
    if D == 0: return None
    c = list(zip(*A))
    return tuple(det3(*zip(*[b if j == i else c[j] for j in range(3)])) / D for i in range(3))
def norm_plane(h):
    a = [F(x) for x in h]; k = next(abs(x) for x in a[:3] if x != 0); return tuple(x / k for x in a)
class Poly:
    """bounded intersection of half-spaces a.x <= d; planes = distinct supporting planes that carry a face"""
    def __init__(s, H):
        H = list(dict.fromkeys(norm_plane(h) for h in H)); V = {}; s.H = H
        for i, j, k in itertools.combinations(range(len(H)), 3):
            p = solve3([H[i][:3], H[j][:3], H[k][:3]], [H[i][3], H[j][3], H[k][3]])
            if p is None or p in V: continue
            if all(dot(h[:3], p) <= h[3] for h in H): V[p] = frozenset(m for m, h in enumerate(H) if dot(h[:3], p) == h[3])
        s.V = sorted(V); on = {}
        for p in s.V:
            for m in V[p]: on.setdefault(m, []).append(p)
        fid = [m for m in sorted(on) if len(on[m]) >= 3 and det_rank(on[m]) == 2]
        s.planes = [H[m] for m in fid]; s.faces = [on[m] for m in fid]
        s.vf = {p: frozenset(i for i, f in enumerate(s.faces) if p in f) for p in s.V}
        s.E = [(p, q) for p, q in itertools.combinations(s.V, 2) if len(s.vf[p] & s.vf[q]) >= 2]
        s.deg = {p: sum(1 for e in s.E if p in e) for p in s.V}
    def sizes(s): return sorted((len(f) for f in s.faces), reverse=True)
    def row(s):
        sz = s.sizes(); top = max(sz + [8])
        fr = ','.join(str(sz.count(n)) for n in range(top, 2, -1)); dg = list(s.deg.values())
        vr = ','.join(str(dg.count(n)) for n in (6, 5, 4, 3))
        assert len(s.V) - len(s.E) + len(s.faces) == 2 and sum(sz) == 2 * len(s.E) == sum(dg) and max(dg) <= 6
        return f'F {len(s.faces)} faces({top}..3) {fr} | vertices(6,5,4,3) {vr} | E {len(s.E)} V {len(s.V)}'
    def key(s): return (len(s.faces), tuple(s.sizes()), len(s.E), tuple(sorted(s.deg.values())))
    def loops(s):
        """each face as a cyclic loop of corners"""
        out = []
        for f in s.faces:
            rest = list(f[1:]); loop = [f[0]]
            while rest:
                cur = loop[-1]; nx = next(q for q in rest if len(s.vf[cur] & s.vf[q]) >= 2); loop.append(nx); rest.remove(nx)
            out.append(loop)
        return out
    def volume(s):
        o = s.centroid_v(); tot = Fr(0)
        for loop in s.loops():
            a = loop[0]; t = sum(det3(sub(a, o), sub(loop[i], o), sub(loop[i + 1], o)) for i in range(1, len(loop) - 1))
            tot += abs(t)
        return tot / 6
    def centroid_v(s): n = len(s.V); return tuple(sum(p[i] for p in s.V) / n for i in range(3))
def det_rank(pts):
    """2 when the points span a plane (not all collinear)"""
    a = pts[0]
    for b in pts[1:]:
        for c in pts[1:]:
            if any(cross(sub(b, a), sub(c, a))): return 2
    return 1
def isometries(A, B, G):
    """all maps x -> M x + t carrying the corner set of A onto that of B and preserving the form x^T G x (G a 3x3 rational Gram
    matrix); returns list of (M rows, t, det). Frame matching: four independent corners of A onto equal-distance 4-tuples of B."""
    def q(u): return sum(G[i][j] * u[i] * u[j] for i in range(3) for j in range(3))
    VA, VB = A.V, B.V
    if len(VA) != len(VB): return []
    fr = None
    for c in itertools.combinations(VA, 4):
        if det3(sub(c[1], c[0]), sub(c[2], c[0]), sub(c[3], c[0])) != 0: fr = c; break
    d = {(i, j): q(sub(fr[i], fr[j])) for i in range(4) for j in range(i)}
    SB = set(VB); out = []
    E0 = [sub(fr[i], fr[0]) for i in (1, 2, 3)]
    def rec(ch):
        k = len(ch)
        if k == 4:
            E1 = [sub(ch[i], ch[0]) for i in (1, 2, 3)]
            # M E0 = E1 (columns): M = E1 * E0^-1
            cols0 = list(zip(*E0)); cols1 = list(zip(*E1)); D = det3(*E0)
            if det3(*E1) == 0: return
            # solve rows of M: M[r] . E0[i] = E1[i][r]
            M = [solve3(E0, [E1[i][r] for i in range(3)]) for r in range(3)]
            t = sub(ch[0], tuple(dot(M[r], fr[0]) for r in range(3)))
            img = set(add(tuple(dot(M[r], p) for r in range(3)), t) for p in VA)
            if img == SB: out.append((M, t, 1 if det3(*M) > 0 else -1))
            return
        for b in VB:
            if b in ch: continue
            if all(q(sub(b, ch[j])) == d[(k, j)] for j in range(k)): rec(ch + [b])
    rec([])
    return out
