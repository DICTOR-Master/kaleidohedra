# DICTO · dictospheres.com — Step 4, exact: DICTO heptahedra in the keyed close-packed cells (DICTO 8 Dec 2026, metal additions
# point 4; the cut of #126 as in the ice paper's Proposition 5). With Claude (Anthropic).
# Each cell is coned from its site; each face is split from its centre into triangles (centre = corner mean; on the rhombi this is the
# area centroid; on the TRD's trapezoids the two differ, so both are reported); each cone tetrahedron (site, centre, V_k, V_k+1) is cut
# as in #126 with the site as the kept corner. KIND (shape) = the Gram matrix of the three edge vectors from the site, up to a
# simultaneous permutation (congruence fixing the kept corner, mirror images together), exact in Q under the metric G(t).
# KEYED KIND = shape + the marks the piece carries on its face part: the face class (in-plane RD rhombus, in-plane TRD trapezoid,
# between rhombus), the unordered pair of corner marks at V_k, V_k+1 (dot or bare) and, at the ideal ratio, whether its face edge is
# one of the RD's marked edges (key P + D). In the tuned lattice (t ≠ 1) the key is the dot alone.
# Per stacking: fcc (all c) uses the RD only, hcp (all h) the TRD only, every other stacking both.
# Controls (must PASS): the RD at t = 1 gives 48 pieces of 1 kind (the lattice-cell census); every cell gives 48 pieces; the pieces'
# volumes sum to 8/9 of the cell. Control (must FAIL): the corner-mean and area-centroid splits of the trapezoids give the same count.
import itertools, sys
from fractions import Fraction as Fr
from cpx import *
from exact_key import faces_of


def gram_key(O, A, B, C, g):
    vs = [sub(X, O) for X in (A, B, C)]; M = [[dot(vs[p], vs[q], g) for q in range(3)] for p in range(3)]
    return min(tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3)))


def gram_key_generic(O, A, B, C):
    """Gram entries as pairs (a, b) meaning a + b·t: equality of these keys = congruence for every t (generic stretch)."""
    vs = [sub(X, O) for X in (A, B, C)]
    ip = lambda p, q: (p[0] * q[0] + (p[0] * q[1] + p[1] * q[0]) / 2 + p[1] * q[1], Fr(2, 3) * p[2] * q[2])
    M = [[ip(vs[p], vs[q]) for q in range(3)] for p in range(3)]
    return min(tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3)))


def centre(f, how):
    if how == 'mean' or len(f) == 3: return mul(Fr(1, len(f)), tuple(sum(x[i] for x in f) for i in range(3)))
    c0 = cross(sub(f[1], f[0]), sub(f[2], f[0])); tot = Fr(0); acc = (Fr(0),) * 3
    for i in range(1, len(f) - 1):
        ci = cross(sub(f[i], f[0]), sub(f[i + 1], f[0])); w = sum(a * b for a, b in zip(ci, c0))
        tot += w; acc = add(acc, mul(w / 3, add(add(f[0], f[i]), f[i + 1])))
    return mul(1 / tot, acc)


def pieces(kind, t, how):
    g = G(t if t is not None else 1); _, FS = faces_of(kind, g); out = []
    for fc in FS:
        f = fc['f']; S = centre(f, how)
        for k in range(len(f)):
            a, b = f[k], f[(k + 1) % len(f)]
            cm = tuple(sorted(['dot' if fc.get('dot') == j else 'bare' for j in (k, (k + 1) % len(f))]))
            edge = fc['cls'] == 'RDin' and frozenset((k, (k + 1) % len(f))) in fc['edges']
            vol = abs(det3(S, a, b)) / 6
            out.append({'key': gram_key((0, 0, 0), S, a, b, g) if t is not None else gram_key_generic((0, 0, 0), S, a, b), 'cls': fc['cls'], 'cm': cm, 'edge': edge, 'vol': vol})
    return out


def census(t, how, keyP):
    res = {}
    for kind in ('RD', 'TRD'):
        P = pieces(kind, t, how)
        shapes = {p['key'] for p in P}
        keyed = {(p['key'], p['cls'], p['cm'], p['edge'] if keyP else None) for p in P}
        res[kind] = (len(P), shapes, keyed, sum(p['vol'] for p in P))
    return res


if __name__ == '__main__':
    ok = True
    for t, label in ((Fr(1), 'ideal ratio (key P + D)'), (Fr(6, 5), 'tuned, t = 6/5 (key D)'), (None, 'tuned, GENERIC t (Gram entries a + b·t compared as polynomials; key D)')):
        for how in ('mean', 'centroid'):
            R = census(t, how, keyP=(t == 1))
            print(f'{label}, faces split at the {"corner mean" if how == "mean" else "area centroid"}:')
            for kind, (n, sh, ky, vol) in R.items():
                print(f'   {kind}: {n} pieces, {len(sh)} shapes, {len(ky)} keyed kinds; cone volume {vol} (coordinate volume of the cell 1)')
                ok &= n == 48 and vol == 1
            for name, cells in (('fcc (c)', ['RD']), ('hcp (h)', ['TRD']), ('any stacking with both letters (dhcp hc, Sm-type hhc, ...)', ['RD', 'TRD'])):
                sh = set().union(*[R[c][1] for c in cells]); ky = set().union(*[R[c][2] for c in cells])
                print(f'   {name}: {len(sh)} shapes, {len(ky)} keyed kinds')
            if t == 1 and how == 'mean':
                ok &= len(R['RD'][1]) == 1; base = (len(R['TRD'][1]), len(R['TRD'][2]))
                shared = R['RD'][1] & R['TRD'][1]
                print(f'   shapes common to RD and TRD: {len(shared)}')
            if t == 1 and how == 'centroid':
                same = (len(R['TRD'][1]), len(R['TRD'][2])) == base
                print(f'   control: corner-mean and area-centroid trapezoid splits give the same counts: {same} (must be False)')
                ok &= not same

    # exceptional stretches: the t > 0 where two shapes distinct for generic t coincide (each Gram entry a + b·t is linear in t)
    def perms_of(k):
        M = [[None] * 3 for _ in range(3)]; idx = [(p, q) for p in range(3) for q in range(p, 3)]
        for (p, q), e in zip(idx, k): M[p][q] = M[q][p] = e
        return [tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3))]
    for how in ('mean', 'centroid'):
        keys = set()
        for kind in ('RD', 'TRD'): keys |= {p['key'] for p in pieces(kind, None, how)}
        keys = sorted(keys); exc = set()
        for k1, k2 in itertools.combinations(keys, 2):
            for k2p in perms_of(k2):
                roots = set(); bad = False
                for (a0, a1), (b0, b1) in zip(k1, k2p):
                    if (a0, a1) == (b0, b1): continue
                    if a1 == b1: bad = True; break
                    roots.add((b0 - a0) / (a1 - b1))
                if not bad and len(roots) == 1:
                    r = roots.pop()
                    if r > 0: exc.add(r)
        print(f'exceptional stretches (faces split at the {"corner mean" if how == "mean" else "area centroid"}): t = s² in {sorted(str(x) for x in exc)}; '
              f't = 6/5 and t = 25/16 (the figure) among them: {Fr(6, 5) in exc or Fr(25, 16) in exc}')
        ok &= Fr(6, 5) not in exc and Fr(25, 16) not in exc
    print('heptahedra fill 8/9 of each cone tetrahedron (three corners of 1/27 cut, #126), hence 8/9 of each cell')
    print('FINAL ok' if ok else 'FINAL FAIL')
