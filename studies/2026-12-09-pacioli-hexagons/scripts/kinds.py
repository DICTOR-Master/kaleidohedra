# DICTO · dictospheres.com — the seven hexagon kinds of the study, exact, each moved to the common centre (an off-centre hexagon slides
# along its normal) and placed on a group axis. Kinds 1–4 are the roof-paths study's four; kind 5 the central section across a five-fold
# (removed: its plane is not perpendicular to a five-fold axis of this dodecahedron; the central section across a genuine five-fold
# axis is a decagon); kind 6 the one further hexagonal section found by sections.py (planes through three corners; central planes
# across the dodecahedron's own symmetry axes). Numbers 5 and 7 are not used.
# Placement: kinds 1, 2 (three-fold symmetry) keep their native plane ⊥ (1, 1, 1) (a three-fold axis of T, O and I alike); θ = 0 is the
# orientation inside the dodecahedron. Kinds 3–7 (two-fold, mirror-only or point symmetry) go onto a two-fold axis: x = (1, 0, 0) for
# T, Td, Th, I, Ih; (1, −1, 0) for O, Oh; at θ = 0 a mirror line of the hexagon lies along y (resp. (1, 1, 0)) and the other mirror
# (if any) along z. With Claude (Anthropic).
import os, sys, json, math
import sympy as sp
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from field import K, PHI, IPHI, vec, sub, add, scl, dot, cross, fl
from dodeca import V, section, poly_sym, angles_deg, sides2

r2, r5 = sp.sqrt(2), sp.sqrt(5)
def ks(x):  # K -> sympy
    a, b, c, d = x.v; return sp.Rational(a) + sp.Rational(b) * r2 + sp.Rational(c) * r5 + sp.Rational(d) * sp.sqrt(10)
def kv(p): return sp.Matrix([ks(x) for x in p])
phi = (1 + r5) / 2


def native():
    out = {}
    # kind 1: the truncated triangle x + y + z = 1 (3 cube corners, 3 roof points)
    P, _ = section(vec(1, 1, 1), K(1)); out[1] = (P, vec(1, 1, 1), K(1), 'truncated triangle (3 long + 3 short)')
    P, _ = section(vec(1, 1, 1), K(0)); out[2] = (P, vec(1, 1, 1), K(0), 'regular hexagon (central, ⊥ three-fold axis)')
    P, _ = section(vec(1, 0, 0), K(0)); out[3] = (P, vec(1, 0, 0), K(0), 'mirror-plane hexagon (4 long + 2 short)')
    P, _ = section(vec(1, -1, 0), K(0)); out[4] = (P, vec(1, -1, 0), K(0), 'diagonal hexagon (2 long + 4 short)')
    n6 = [K(-1) + K(0, 0, 1), K(3) + K(0, 0, 1), K(-3) - K(0, 0, 1)]; d6 = K(-1) + K(0, 0, 1)
    P, _ = section(n6, d6); out[6] = (P, n6, d6, 'three-corner hexagon (off-centre, one mirror)')
    return out


def mirror_dirs(C, n):
    """In-plane mirror line directions (exact, from the centre C=0 of a centred polygon C) — through a corner or an edge midpoint."""
    k = len(C); out = []
    cands = [C[j] for j in range(k)] + [scl(K(1) / 2, add(C[j], C[(j + 1) % k])) for j in range(k)]
    for d in cands:
        if all(x.iszero() for x in d): continue
        dd = dot(d, d)
        refl = lambda p: sub(scl(K(2) * dot(p, d) / dd, d), p)   # reflection in the line through 0 along d (within the plane)
        S = {tuple(x.v for x in p) for p in C}
        if all(tuple(x.v for x in refl(p)) in S for p in C):
            if not any(all((cross(d, e)[i]).iszero() for i in range(3)) for e in out): out.append(d)
    return out


def build():
    nat = native(); res = {}
    for kd, (P, n, d, name) in nat.items():
        assert P is not None and len(P) == 6, kd
        nn = dot(n, n); foot = scl(d / nn, n)
        C = [sub(p, foot) for p in P]
        order, rot = poly_sym(C)
        mir = mirror_dirs(C, n)
        rec = {'name': name, 'sym_order': order, 'rot_order': rot, 'mirrors': len(mir), 'offset2': repr(d * d / nn),
               'sides2': [repr(x) for x in sides2(C)], 'angles': [round(a, 4) for a in angles_deg(C)]}
        if kd in (1, 2):
            rec['place'] = {'3': {'A': [kv(c) for c in C], 'm': (1, 1, 1)}}
        else:
            if mir: e = mir[0]
            else:   # kind 7: no mirror; reference = a two-fold axis of the other dodecahedron perpendicular to n
                from dodeca import EDGES
                cand = [[V[i][1] + V[j][1], V[i][0] + V[j][0], V[i][2] + V[j][2]] for i, j in EDGES]   # two-fold axes of the other dodecahedron
                e = next(c for c in cand if dot(c, n).iszero())
            assert dot(e, n).iszero()
            ns, es = kv(n), kv(e); w = ns.cross(es)
            Fn = sp.Matrix.hstack(ns / sp.sqrt(ns.dot(ns)), es / sp.sqrt(es.dot(es)), w / sp.sqrt(w.dot(w)))   # native frame (columns)
            Ct = [Fn.T * kv(c) for c in C]                                     # coordinates in (n̂, ê, n̂×ê)
            res_place = {}
            for fam, (m, e2, e3) in {'T': ((1, 0, 0), (0, 1, 0), (0, 0, 1)), 'O': ((1, -1, 0), (1, 1, 0), (0, 0, 1))}.items():
                M = sp.Matrix.hstack(*(sp.Matrix(v) / sp.sqrt(sp.Matrix(v).dot(sp.Matrix(v))) for v in (m, e2, e3)))
                assert sp.simplify(M.det() - 1) == 0
                res_place[fam] = {'A': [(M * c).applyfunc(lambda z: sp.radsimp(sp.nsimplify(sp.simplify(z)))) for c in Ct], 'm': m}
            rec['place'] = res_place
        res[kd] = rec
    return res


KINDS = build()
if __name__ == '__main__':
    ok = True
    for kd, r in KINDS.items():
        print(f"kind {kd}: {r['name']} | symmetry order {r['sym_order']} (rotations {r['rot_order']}, mirrors {r['mirrors']}) | sides² {r['sides2']} | angles {r['angles']} | offset² {r['offset2']}")
        for fam, pl in r['place'].items():
            A = pl['A']; m = sp.Matrix(pl['m'])
            # checks: in the plane ⊥ m, centred, same side lengths as the native polygon
            ok &= all(sp.simplify(a.dot(m)) == 0 for a in A)
            s2 = [sp.nsimplify(sp.simplify((A[(j + 1) % 6] - A[j]).dot(A[(j + 1) % 6] - A[j]))) for j in range(6)]
            nat = [sp.sympify(x.replace('−', '-').replace('·', '*').replace('√10', 'sqrt(10)').replace('√5', 'sqrt(5)').replace('√2', 'sqrt(2)')) for x in r['sides2']]
            same = all(sp.simplify(a - b) == 0 for a, b in zip(s2, nat)); ok &= same
            print('   place', fam, 'axis', pl['m'], 'sides match:', same, '| corners:', [[str(sp.simplify(z)) for z in a] for a in A[:2]], '...')
    from pacioli import controls
    ok &= controls()
    print('FINAL ok' if ok else 'FINAL FAIL')
