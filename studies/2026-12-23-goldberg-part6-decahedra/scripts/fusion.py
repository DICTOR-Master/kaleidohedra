"""Part VI (23 Dec 2026): Goldberg's fusions. Purpose: test, for one or two exact members of each heptahedron he names (7-XIII,
7-XIV, 7-XVII, 7-XXVII, 7-XXIX and their -0/-1 forms, as rebuilt in the 5 December study for Part III), every way of joining the
piece face to face with its mirror image (and with a direct copy), keeping the convex unions, and list their face-vertex
formulas; then join the convex pairs again in the same way (four pieces). The formulas are compared with the decahedra of the
1982 table (10-II to 10-VIII, 10-XII, 10-XVI) and the clusters 74-74, (12)0-68 and 66-92 of its text.
Run with a Python that has sympy (the 5 December library imports it). With Claude (Anthropic)."""
import sys, os, itertools
from fractions import Fraction as Fr
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts')
sys.path.insert(0, LIB); sys.path.insert(0, HERE)
import heptahedra as HP
from exact_cuts import hullH, piece, volume, signature, dot, cr, sub, det3, order_face, faces as faces_of
from exact_halves import gram, inv3, mat_vec

def ginv(G): return inv3([[Fr(str(x)) for x in r] for r in G])
def gnormal(G, f):
    """a Gram normal of the face (corner list f): the vector n with gram(n, e) = 0 for the edges e of f"""
    a, b, c = f[0], f[1], f[2]
    w = cr(sub(b, a), sub(c, a))
    return mat_vec(ginv(G), w)
def solve_lin(E, F_):
    """A with A E[k] = F_[k], k = 0, 1, 2 (columns)"""
    Em = [[E[j][i] for j in range(3)] for i in range(3)]; Fm = [[F_[j][i] for j in range(3)] for i in range(3)]
    Ei = inv3(Em)
    return [[sum(Fm[i][k] * Ei[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def keeps(A, G):
    Gf = [[Fr(str(x)) for x in r] for r in G]
    U = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
    return all(gram(mat_vec(A, u), mat_vec(A, v), Gf) == gram(u, v, Gf) for u in U for v in U)
def app(A, t, p): return tuple(x + y for x, y in zip(mat_vec(A, p), t))
def poly(pts):
    """(corners, faces as ordered corner lists, volume) of the convex hull"""
    H = hullH(pts); V, F = piece(H); return V, [order_face(f) for f in F], volume(V, F)
def glue_all(P, Q, G):
    """all placements T(Q) sharing a whole face with P (T a Gram isometry, T(Q) on the far side), with convex union"""
    VP, FP, vP = poly(P); VQ, FQ, vQ = poly(Q)
    cP = tuple(sum(v[k] for v in VP) / len(VP) for k in range(3))
    Gf = [[Fr(str(x)) for x in r] for r in G]
    out = []
    for f in FP:
        nP = gnormal(G, f)
        if dot(cr(sub(f[1], f[0]), sub(f[2], f[0])), sub(cP, f[0])) > 0: nP = tuple(-x for x in nP)   # outward
        for g in FQ:
            if len(g) != len(f): continue
            n = len(g)
            for r in range(n):
                for rev in (False, True):
                    gg = g[r:] + g[:r]
                    if rev: gg = [gg[0]] + gg[1:][::-1]
                    if any(gram(sub(gg[(i+1) % n], gg[i]), sub(gg[(i+1) % n], gg[i]), Gf) != gram(sub(f[(i+1) % n], f[i]), sub(f[(i+1) % n], f[i]), Gf) for i in range(n)): continue
                    nQ = gnormal(G, gg)
                    for sgn in (1, -1):
                        A = solve_lin([sub(gg[1], gg[0]), sub(gg[2], gg[0]), nQ], [sub(f[1], f[0]), sub(f[2], f[0]), tuple(sgn * x for x in nP)])
                        if not keeps(A, G): continue
                        t = sub(f[0], mat_vec(A, gg[0]))
                        img = [app(A, t, p) for p in VQ]
                        if not all(app(A, t, p) in set(f) or True for p in gg): continue
                        if {app(A, t, p) for p in gg} != set(f): continue
                        # far side
                        side = [dot(cr(sub(f[1], f[0]), sub(f[2], f[0])), sub(p, f[0])) for p in img]
                        sP = dot(cr(sub(f[1], f[0]), sub(f[2], f[0])), sub(cP, f[0]))
                        if any(s * sP > 0 for s in side): continue
                        U = sorted(set(VP) | set(img)); VU, FU, vU = poly(U)
                        if vU == vP + vQ:
                            out.append((VU, FU, det3(*A) > 0, img))
    return out
def key_of(V, F):
    return signature(V, [frozenset(f) for f in F])
MIRROR = {'I3': [[-1, 0, 0], [0, 1, 0], [0, 0, 1]], 'GP3': [[1, 1, 0], [0, -1, 0], [0, 0, 1]]}
def mirror(pts, G):
    M = MIRROR['GP3' if G == HP.GP3 else 'I3']
    return [tuple(Fr(x) for x in mat_vec(M, p)) for p in pts]
TARGET10 = {'16 28-404': '10-II', '17 46-72': '10-III', '18 64-145': '10-IV', '18 64-226': '10-V', '19 244-56': '10-VI',
            '19 244-137': '10-VII or 10-VIII', '18 1036-64': '10-XII or 10-XIII', '21 1090-3(10)': '10-XVI'}
TARGET4 = {'20 74-74': '74-74 (eleven faces, four 7-XXVII)', '24 (12)0-68': '(12)0-68 (four 7-XXIX-1)', '21 66-92': '66-92 = 12-VI-0'}
def run(key, reps):
    e = next(x for x in HP.ENTRIES if x['key'] == key); G = e['G']
    for rep in reps:
        P, _, _ = HP.numeric(e['build'], rep)
        pts = [tuple(Fr(x) for x in p) for p in P.pts]
        M = mirror(pts, G)
        res = Counter(); found = {}
        for lab, Q in (('mirror', M), ('direct', pts)):
            for VU, FU, proper, img in glue_all(pts, Q, G):
                F_, E_, code = key_of(VU, FU); k = (lab, F_, f'{E_} {code}')
                res[k] += 1; found.setdefault(k, (VU, FU))
        print(f'{key} at {rep}: convex unions of two copies sharing a face:')
        for k, v in sorted(res.items()):
            tag = TARGET10.get(k[2], '') if k[1] == 10 else ''
            print(f'   {k[0]:6s} F{k[1]} E{k[2]} ({v} placements) {("= Goldberg " + tag) if tag else ""}')
        # second step: join convex pairs (mirror pairs) with a mirror or direct copy of the pair
        if key in ('7-XXVII', '7-XXIX', '7-XXIX-1', '7-XXVII-1'):
            res4 = Counter()
            for k, (VU, FU) in found.items():
                if k[0] != 'mirror': continue
                U = sorted(VU)
                for lab, Q in (('mirror', mirror(U, G)), ('direct', U)):
                    for VW, FW, proper, img in glue_all(U, Q, G):
                        F_, E_, code = key_of(VW, FW); res4[(k[1], k[2], lab, F_, f'{E_} {code}')] += 1
            for k, v in sorted(res4.items()):
                if k[3] in (11, 12): print(f'   four pieces: pair F{k[0]} E{k[1]} + {k[2]} pair -> F{k[3]} E{k[4]} ({v}) {TARGET4.get(k[4], "")}')
        sys.stdout.flush()
    return True
if __name__ == '__main__':
    R = Fr
    done = []
    done.append(run('7-XXIX', [(R(1, 4), 1), (R(1, 3), 2)]))
    done.append(run('7-XXIX-1', [(R(1, 4), 1, R(1, 2))]))
    done.append(run('7-XXVII', [(R(1, 4), 1), (R(1, 3), 2)]))
    done.append(run('7-XXVII-1', [(R(1, 4), 1, R(1, 2))]))
    done.append(run('7-XIII', [(3, 1, 2), (4, 1, 3)]))
    done.append(run('7-XIII-0', [(2, 1), (3, 1)]))
    done.append(run('7-XIV', [(1,), (R(1, 2),)]))
    done.append(run('7-XIV-0', [()]))
    done.append(run('7-XVII', [(3, 1), (1, 2)]))
    print('FINAL ok' if len(done) == 9 and all(done) else 'FINAL FAIL (a run did not complete)')
