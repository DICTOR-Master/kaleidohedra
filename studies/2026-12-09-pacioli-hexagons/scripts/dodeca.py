# DICTO · dictospheres.com — the regular dodecahedron of Euclid's roofs (cube edge 2), exact in Q(√5), and its plane sections.
# Corners: cube (±1, ±1, ±1) and roof points = cyclic permutations of (0, ±φ, ±1/φ) (studies/2026-12-09-roof-paths). With Claude (Anthropic).
import itertools, math
from field import K, PHI, IPHI, vec, sub, add, scl, dot, cross, fl

V = [vec(*v) for v in itertools.product((1, -1), repeat=3)]
for s1, s2 in itertools.product((1, -1), repeat=2):
    for c in range(3):
        w = [K(0), s1 * PHI, s2 * IPHI]; V.append(w[-c:] + w[:-c] if c else w)
E2 = (2 * IPHI) * (2 * IPHI)
EDGES = [(i, j) for i, j in itertools.combinations(range(20), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == E2]
assert len(EDGES) == 30


def section(n, d):
    """Polygon of the plane n·x = d (n, d exact): corners on the plane and edge crossings, in cyclic order. None if < 3 points."""
    sv = [dot(n, v) - d for v in V]
    on = [i for i in range(20) if sv[i].iszero()]
    pts = [V[i] for i in on]
    for i, j in EDGES:
        a, b = sv[i].sign(), sv[j].sign()
        if a * b < 0:
            t = sv[i] / (sv[i] - sv[j]); pts.append(add(V[i], scl(t, sub(V[j], V[i]))))
    if len(pts) < 3: return None, on
    c = scl(K(1) / len(pts), [sum((p[k] for p in pts), K(0)) for k in range(3)])
    u = sub(pts[0], c); w = cross(n, u)
    pts.sort(key=lambda q: math.atan2(float(dot(sub(q, c), w)), float(dot(sub(q, c), u))))
    return pts, on


def poly_key(P):
    """Congruence key of a planar polygon: min over the 2k dihedral relabellings of the cyclic sequence (side², dot of the two edges at
    each corner). Exact."""
    k = len(P); best = None
    for rev in (False, True):
        Q = P[::-1] if rev else P
        for r in range(k):
            R = Q[r:] + Q[:r]
            seq = []
            for j in range(k):
                a, b, c = R[j - 1], R[j], R[(j + 1) % k]
                e1, e2 = sub(a, b), sub(c, b)
                seq.append((dot(sub(c, b), sub(c, b)).v, dot(e1, e2).v))
            t = tuple(seq)
            if best is None or t < best: best = t
    return best


def poly_sym(P):
    """Order of the planar symmetry group of a polygon (rotations, reflections), from the exact cyclic sequence."""
    k = len(P); base = None; cnt = 0; rot = 0
    def seq(R):
        out = []
        for j in range(k):
            a, b, c = R[j - 1], R[j], R[(j + 1) % k]
            out.append((dot(sub(c, b), sub(c, b)).v, dot(sub(a, b), sub(c, b)).v))
        return tuple(out)
    s0 = seq(P)
    for rev in (False, True):
        Q = P[::-1] if rev else P
        for r in range(k):
            R = Q[r:] + Q[:r]
            if rev:  # reversed order: side j goes to the next corner in the reversed list; same seq definition
                pass
            if seq(R) == s0:
                cnt += 1; rot += (not rev)
    return cnt, rot          # (order of the dihedral group, order of its rotation part)


def angles_deg(P):
    k = len(P); out = []
    for j in range(k):
        a, b, c = fl(P[j - 1]), fl(P[j]), fl(P[(j + 1) % k])
        e1 = [x - y for x, y in zip(a, b)]; e2 = [x - y for x, y in zip(c, b)]
        out.append(math.degrees(math.acos(sum(x * y for x, y in zip(e1, e2)) / math.sqrt(sum(x * x for x in e1) * sum(x * x for x in e2)))))
    return out


def sides2(P):
    k = len(P); return [dot(sub(P[(j + 1) % k], P[j]), sub(P[(j + 1) % k], P[j])) for j in range(k)]
