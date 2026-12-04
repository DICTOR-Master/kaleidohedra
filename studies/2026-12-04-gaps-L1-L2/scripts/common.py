# Shared exact objects for leads L1 and L2 (study 2026-12-04-gaps-L1-L2). With Claude (Anthropic).
# The DICTO Ogdoecontahedron (OG) is rebuilt exactly in Q(sqrt5) by the same lines as #39's script
# studies/2026-10-19-five-fold-octet/exact_upward.py (frame: icosidodecahedron of circumradius phi), using that study's exact
# arithmetic (exact_cycle.Q5, step) and hull code (exact_shells.polytope, solid). Nothing here is float-decided: floats only
# propose candidates (hull planes, corner guesses), every kept fact is an exact equality or sign in Q(sqrt5).
import itertools, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
OCTET = os.path.normpath(os.path.join(HERE, '..', '..', '2026-10-19-five-fold-octet'))
GOLD = os.path.normpath(os.path.join(HERE, '..', '..', '2026-12-03-heptahedra-goldberg'))
sys.path.insert(0, OCTET)
from exact_cycle import Q5, Fr, PHI, dot, step          # noqa: E402
from exact_shells import polytope, solid, cross, sub     # noqa: E402

def og():
    """Exact OG corners split as (ID, X, apex): 30 + 60 + 12 = 102 (exact_upward.py, lines 15-31)."""
    z, h = Q5(0), Q5(Fr(1, 2))
    I = [v for a, b in ((h, PHI / 2),) for v in [(z, sa * a, sb * b) for sa in (1, -1) for sb in (1, -1)] +
         [(sb * b, z, sa * a) for sa in (1, -1) for sb in (1, -1)] + [(sa * a, sb * b, z) for sa in (1, -1) for sb in (1, -1)]]
    CI, FI = polytope(solid(I)); tri = [[CI[j] for j in o] for o, _ in FI]
    cent = lambda P: tuple(sum((p[k] for p in P), Q5(0)) / len(P) for k in range(3))
    ID = list({tuple(x + y for x, y in zip(p, q)) for t in tri for p, q in itertools.combinations(t, 2)})
    CD, FD = polytope(solid(ID)); T3 = [[CD[j] for j in o] for o, _ in FD if len(o) == 3]
    RT = step(ID)[0]
    A5 = [v for v in RT if len([w for w in ID if (dot(v, w) - dot(w, w)).sign() == 0]) == 5]
    X = list(dict.fromkeys(tuple(2 * cent(t)[k] - v[k] for k in range(3)) for t in T3 for v in t))
    apex = []
    for a5 in A5:
        cs = sorted(ID, key=lambda v: -dot(v, a5).f())[:5]; xs = sorted(X, key=lambda v: -dot(v, a5).f())[:5]; c0 = cs[0]
        x2 = sorted(xs, key=lambda v: sum((v[k] - c0[k]).f() ** 2 for k in range(3)))[:2]
        n = cross(sub(x2[0], c0), sub(x2[1], c0)); t_ = dot(n, c0) / dot(n, a5); apex.append(tuple(t_ * x for x in a5))
    assert len(set(ID + X + apex)) == 102
    return ID, X, apex

def hull_faces(S):
    """Exact faces of conv(S) as sets of corner indices: planes from exact_shells.solid (each asserted exactly: all of S on one
    side, the listed corners on the plane); membership re-tested exactly here."""
    H = solid(S); F = []
    for n, d in H:
        f = frozenset(j for j, v in enumerate(S) if (dot(n, v) - d) == Q5(0))
        assert all((dot(n, v) - d).sign() <= 0 for v in S)
        if len(f) >= 3 and f not in F: F.append(f)
    return F

def norm2(v): return dot(v, v)
def is_zero(v): return all(x == Q5(0) for x in v)
def same_ray(p, q): return is_zero(cross(p, q)) and dot(p, q).sign() > 0

def icosahedron():
    """Standard icosahedron (0, +-1, +-phi) and cyclic, exact."""
    V = []
    for a in (1, -1):
        for b in (1, -1):
            v = (Q5(0), Q5(a), b * PHI); V += [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
    E = [(i, j) for i, j in itertools.combinations(range(12), 2) if norm2(sub(V[i], V[j])) == Q5(4)]
    F = [t for t in itertools.combinations(range(12), 3) if all((a, b) in E for a, b in itertools.combinations(t, 2))]
    assert len(E) == 30 and len(F) == 20
    return V, E, F
