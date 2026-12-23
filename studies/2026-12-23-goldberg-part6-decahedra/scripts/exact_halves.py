"""Part VI (23 Dec 2026): halves of Goldberg's twelve-faced cells and of the ten-of-diamonds. Purpose: for each parent named in
Goldberg's 1982 table (12-II rectangular honeycomb cell, 12-V trapezoidal honeycomb cell, 12-VI-0 reduced trapezo-rhombic
dodecahedron, the ten-of-diamonds), compute its symmetries exactly (Gram form of the frame), and for every involution scan
the planes it swaps (all planes through the centre for the point reflection; the planes through the axis for a half-turn),
listing the face-vertex formulas of the halves, to find Goldberg's 10-XX, 10-XXI, 10-XIV, 10-XXV. With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as Fr
from exact_cuts import (dot, cr, sub, det3, polytope, faces, hullH, volume, signature, hex_border, piece)

GP3 = [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), Fr(1)]]
I3 = [[Fr(int(i == j)) for j in range(3)] for i in range(3)]
def gram(u, v, G): return sum(u[i] * G[i][j] * v[j] for i in range(3) for j in range(3))
def inv3(M):
    D = det3(*M)
    C = [[(M[(j+1)%3][(i+1)%3]*M[(j+2)%3][(i+2)%3] - M[(j+1)%3][(i+2)%3]*M[(j+2)%3][(i+1)%3]) for j in range(3)] for i in range(3)]
    return [[Fr(C[i][j], 1) / D for j in range(3)] for i in range(3)]
def mat_vec(M, v): return tuple(sum(M[i][j] * v[j] for j in range(3)) for i in range(3))
def symmetries(P, G):
    """affine maps x -> A x + t carrying the corner set P onto itself and keeping the Gram form G"""
    P = sorted(set(P)); S = set(P)
    base = [P[0]]
    for p in P[1:]:
        if len(base) == 1 and p != base[0]: base.append(p)
        elif len(base) == 2 and any(cr(sub(base[1], base[0]), sub(p, base[0]))): base.append(p)
        elif len(base) == 3 and det3(sub(base[1], base[0]), sub(base[2], base[0]), sub(p, base[0])) != 0: base.append(p); break
    E = [sub(b, base[0]) for b in base[1:]]
    d2 = lambda a, b: gram(sub(a, b), sub(a, b), G)
    Binv = inv3([[E[j][i] for j in range(3)] for i in range(3)])
    out = []
    for img in itertools.permutations(P, 4):
        if any(d2(base[i], base[j]) != d2(img[i], img[j]) for i in range(4) for j in range(i)): continue
        F_ = [sub(b, img[0]) for b in img[1:]]
        Fm = [[F_[j][i] for j in range(3)] for i in range(3)]
        A = [[sum(Fm[i][k] * Binv[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
        t = sub(img[0], mat_vec(A, base[0]))
        if all(gram(mat_vec(A, u), mat_vec(A, v), G) == gram(u, v, G) for u in [(1,0,0),(0,1,0),(0,0,1)] for v in [(1,0,0),(0,1,0),(0,0,1)]) and \
           {tuple(a + b for a, b in zip(mat_vec(A, p), t)) for p in P} == S:
            out.append((A, t))
    return out
def apply(g, p): A, t = g; return tuple(a + b for a, b in zip(mat_vec(A, p), t))
def is_invol(g, P): return all(apply(g, apply(g, p)) == p for p in P) and any(apply(g, p) != p for p in P)
def kernel_dirs(A):
    """fixed directions of the linear part (A v = v), as a list of basis vectors (exact, small cases)"""
    M = [[A[i][j] - (i == j) for j in range(3)] for i in range(3)]
    # brute force small integer vectors
    vs = [v for v in itertools.product(range(-3, 4), repeat=3) if any(v) and all(x == 0 for x in mat_vec(M, v))]
    return vs
def scan(name, P, G, gold, ts=None):
    """halves of hull(P) by planes swapped by an involutive symmetry; report formulas; return the members matching gold"""
    H0 = hullH(P); V0, F0 = piece(H0); vol0 = volume(V0, F0)
    c = tuple(sum(p[k] for p in V0) / len(V0) for k in range(3))
    syms = symmetries(V0, G)
    print(f'== {name}: {len(V0)} corners, {signature(V0, F0)}, volume {vol0}, {len(syms)} symmetries')
    hits = []
    ts = ts or sorted({Fr(p, q) for q in range(1, 7) for p in range(-18, 19)})
    tried = set()
    for g in syms:
        if not is_invol(g, V0): continue
        A, t = g
        fix = kernel_dirs(A)
        # dual: plane normals n (functionals) with n(g x) - n(c) = -(n(x) - n(c)): n A = -n
        Mt = [[A[j][i] + (i == j) for j in range(3)] for i in range(3)]
        ns = [n for n in itertools.product(range(-3, 4), repeat=3) if any(n) and all(x == 0 for x in mat_vec(Mt, n))]
        if not ns: continue
        # basis of the normal space
        basis = []
        for n in ns:
            if not basis: basis.append(n)
            elif len(basis) == 1 and any(cr(basis[0], n)): basis.append(n)
            elif len(basis) == 2 and det3(basis[0], basis[1], n) != 0: basis.append(n)
        kind = {3: 'point reflection', 2: 'half-turn', 1: 'mirror'}[len(basis)]
        cands = []
        if len(basis) == 1: cands = [basis[0]]
        elif len(basis) == 2: cands = [basis[0]] + [tuple(basis[1][i] + s * basis[0][i] for i in range(3)) for s in ts]
        else:
            cands = [tuple(x) for x in itertools.product(range(-3, 4), repeat=3) if any(x)]
        rows = []
        for n in cands:
            key = tuple(Fr(x) / max(abs(y) for y in n if y) for x in n)
            if key in tried: continue
            tried.add(key)
            d = dot(n, c)
            V, F = piece(H0 + [(n, d)]); V2, F2 = piece(H0 + [(tuple(-x for x in n), -d)])
            sg = signature(V, F)
            if volume(V, F) * 2 != vol0: continue
            rows.append((n, sg, kind))
            if sg[0] == 10 and f'{sg[1]} {sg[2]}' == gold: hits.append((n, kind, V, F))
        from collections import Counter
        cnt = Counter((r[1]) for r in rows)
        print(f'   {kind} (linear part fixes {fix[:1]}): {len(rows)} planes; formulas of the halves: ' +
              '; '.join(f'F{k[0]} E{k[1]} {k[2]} x{v}' for k, v in sorted(cnt.items())))
    print(f'   matches of Goldberg {gold}: {len(hits)}' + (f'; e.g. normal {hits[0][0]} ({hits[0][1]})' if hits else ''))
    return hits, V0

if __name__ == '__main__':
    out = {}
    # 12-II, rectangular honeycomb cell (Part IV's cell12 a b u w L), two rational members
    def cell12(a, b, u, w, L):
        return [(x, y, s * L) for x in (a, -a) for y in (b, -b) for s in (1, -1)] + \
               [(x, 0, s * (L + w)) for x in (a, -a) for s in (1, -1)] + [(0, y, s * (L + u)) for y in (b, -b) for s in (1, -1)] + \
               [(0, 0, s * (L + u + w)) for s in (1, -1)]
    for prm in [(1, 2, Fr(1, 2), Fr(1, 2), 1), (Fr(3, 2), 1, Fr(1, 3), Fr(3, 4), Fr(1, 2))]:
        h, V0 = scan(f'12-II cell12{prm}', cell12(*prm), I3, '22 3052-2(12)')
        for n, kind, V, F in h[:6]: print('      10-XXI normal', n, kind)
        out['10-XXI', prm] = h
    TRAP = [(Fr(-3,2),1,-2),(Fr(-3,2),1,2),(-1,0,Fr(-29,12)),(-1,0,Fr(29,12)),(Fr(-1,2),-1,-2),(Fr(-1,2),-1,2),(0,-1,Fr(-25,12)),(0,-1,Fr(25,12)),
            (0,Fr(1,2),Fr(-17,6)),(0,Fr(1,2),Fr(17,6)),(0,1,Fr(-11,4)),(0,1,Fr(11,4)),(Fr(1,2),-1,-2),(Fr(1,2),-1,2),(1,0,Fr(-29,12)),(1,0,Fr(29,12)),
            (Fr(3,2),1,-2),(Fr(3,2),1,2)]
    TRAP = [tuple(Fr(x) for x in p) for p in TRAP]
    h, V0 = scan('12-V trapezoidal honeycomb cell (Part IV trap12V)', TRAP, I3, '23 2260-1(14)')
    for n, kind, V, F in h[:8]: print('      10-XX normal', n, kind)
    out['10-XX'] = h
    # 12-VI-0: reduced trapezo-rhombic dodecahedron, hexagonal frame (60 degree axes), regular hexagon, caps mirror images, h = 2c
    HV = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]
    def trd0(c):
        pts = [(0, 0, 3 * c), (0, 0, -c)]
        for j, (x, y) in enumerate(HV):
            pts += [(x, y, 0), (x, y, 2 * c)] if j % 2 else [(x, y, c)]
        return [tuple(Fr(v) for v in p) for p in pts]
    for cc in [Fr(1), Fr(1, 2)]:
        h, V0 = scan(f'12-VI-0 reduced trapezo-rhombic dodecahedron (c = {cc})', trd0(cc), GP3, '19 1054-56')
        for n, kind, V, F in h[:6]: print('      10-XIV normal', n, kind)
        out['10-XIV', cc] = h
        h2, _ = scan(f'12-VI-0 (c = {cc}) halves of 10-XII type', trd0(cc), GP3, '18 1036-64')
        for n, kind, V, F in h2[:4]: print('      1036-64 half normal', n, kind, 'hexagon border', hex_border(V, F))
    TOD = [(1,0,0),(-1,0,0),(0,Fr(1,2),0),(0,Fr(-1,2),0),(0,1,1),(0,-1,1),(Fr(1,2),0,1),(Fr(-1,2),0,1)]
    TOD = [tuple(Fr(x) for x in p) for p in TOD]
    H0 = hullH(TOD); V0, F0 = piece(H0); print('== ten-of-diamonds (Part IV corners):', signature(V0, F0), 'volume', volume(V0, F0))
    Vl, Fl = piece(H0 + [((0, 0, 1), Fr(1, 2))]); print('   octagon-ten = cut z <= 1/2 (midway between the rhombs):', signature(Vl, Fl), 'volume', volume(Vl, Fl))
    ok = signature(V0, F0) == (10, 16, '28-404') and signature(Vl, Fl) == (10, 20, '100054-20(10)')
    print('   10-II (Goldberg 16, 28-404) and 10-XXV (Goldberg 20, 100054-20(10)):', 'ok' if ok else 'DIFFERS')
    print('FINAL ok' if ok and all(out[k] for k in out) else 'FINAL see lines')
