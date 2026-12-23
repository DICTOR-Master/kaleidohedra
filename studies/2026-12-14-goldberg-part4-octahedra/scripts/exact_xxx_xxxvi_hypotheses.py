"""Part IV (23 Dec 2026; DICTO's question: what are 8-XXX and 8-XXXVI really, if Goldberg's data carry a small mistake or typo?).

Step 1 (printed data, consistency): Goldberg's rows (table_check.py transcription) and Federico's Table I rows (p4fed.py):
  8-XXX   F50, 18 edges, 3113-(12), "1/4 of regular hexagonal prism"; Federico 50 = 3113-(12), symmetry 2, complexity 6320.
  8-XXXVI F105, 16 edges, 2024-28, "1/4 of 16-faced space-filler, 1/2 of 11-faced space-filler"; Federico 105 = 2024-28, sym 2, 2562.
  Checked here: faces 8, 2E = sum of face sides = sum of degrees, Euler, the Federico row's formula = the printed formula. All hold, so
  the printed numbers are mutually consistent; and every single change of one digit, or swap of two digits, in either formula breaks
  one of these checks (enumerated below; 3113 is a palindrome, so reading it backwards changes nothing). The nearest consistent
  formula with the same vertex part is 1331-(12) (Federico 56): hexagons and triangles exchanged with pentagons and quadrilaterals,
  two digits changed, and the Federico number too; it is tested as X4 for completeness.
Step 2 (single-error hypotheses, each tested exactly in step 3):
  X1 8-XXX is a HALF (not a quarter) of the regular hexagonal prism;  X2 a THIRD, SIXTH or EIGHTH;  X3 a quarter of another parent
  (truncated octahedron, rhombic dodecahedron, elongated dodecahedron, 16-I);  X4 its formula with two digits exchanged in value (1331-(12), F56; not a single error);
  X5 a neighbour's data copied into the row (the quarter of the prism is a symbol whose true formula is another row's).
  Y1 8-XXXVI is a HALF of 16-I;  Y2 a THIRD, SIXTH or EIGHTH of 16-I;  Y3 a quarter of another parent (regular hexagonal prism,
  truncated octahedron, rhombic dodecahedron, elongated dodecahedron);  Y4 a single digit of its formula wrong (none consistent).
Step 3 (exact search spaces): parents as below; cuts (a) one plane through the centre, (b) two planes through the centre, normals
  primitive integer vectors with entries at most N (in the triangular frame for the prism); (c) Dirichlet cells of the orbit of a
  point (coordinates at most M) under every subgroup of order n = 2, 3, 4, 6, 8 of the parent's symmetry group (these n cells always
  fill the parent). A cell is a FOUND n-th part only if its volume is 1/n of the parent and n congruent copies fill the parent: by
  construction for (c); for (a) when the other half is congruent (exact isometry test); for (b) when all four cells are congruent
  (n = 4), or when the images of the cell under a symmetry of order n have pairwise disjoint interiors (exact separating plane).
  For every FOUND cell with a target formula, its Federico data (symmetry, spanning trees) are computed (p4fed.py).
Controls: the earlier script's controls (8-XXXIII, 8-XXXIV as quarters of 16-I); the eighth of the cube by three planes
  (0-6-0 control: the cube [-1,1]^3 is cut into eight unit cubes, F6 found as a FOUND 1/8 by Dirichlet of the group of order 8).
With Claude (Anthropic)."""
import sys, os, itertools, math
from fractions import Fraction as R
from collections import Counter
from multiprocessing import Pool
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
import exact_xxx_xxxvi_search as S
from p4fed import federico, FED
dot, cross, solve = S.dot, S.cross, S.solve
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
def mul(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def apply(M, p): return tuple(sum(M[i][k] * p[k] for k in range(3)) for i in range(3))
# ---- step 1 ----
def digits(s):
    import re
    return [int(x.strip('()')) for x in re.findall(r'\(\d+\)|\d', s)][::-1]
def consistent(ff, vf, E):
    f, v = digits(ff), digits(vf)
    return sum(f) == 8 and sum((k + 3) * n for k, n in enumerate(f)) == 2 * E and sum(v) == E - 6 and sum((k + 3) * n for k, n in enumerate(v)) == 2 * E
def variants(ff):
    out = set()
    for i in range(len(ff)):
        for d in '0123456789':
            if d != ff[i]: out.add(ff[:i] + d + ff[i + 1:])
    for i, j in itertools.combinations(range(len(ff)), 2):
        l = list(ff); l[i], l[j] = l[j], l[i]; out.add(''.join(l))
    out.add(ff[::-1]); out.discard(ff)
    return sorted(out)
def step1():
    print('STEP 1: printed data')
    for sym, F, E, ff, vf in (('8-XXX', 50, 18, '3113', '(12)'), ('8-XXXVI', 105, 16, '2024', '28')):
        row = FED[F]
        print(f'  {sym}: F{F}, {E} edges, {ff}-{vf}: consistent (8 faces, 2E, Euler, degrees) {consistent(ff, vf, E)}; '
              f'Federico {F} row {row}: formula agrees {row[:2] == (ff, vf)}')
        for Ex in range(12, 22):
            ok = [w for w in variants(ff) if consistent(w, vf, Ex)]
            if ok: print(f'    one-digit change, swap or reversal of {ff} consistent with {Ex} edges and vertex part {vf}: {ok}')
        print(f'    Federico rows with the same vertex part: ' + ', '.join(f'F{k} {r[0]}-{r[1]}' for k, r in sorted(FED.items()) if r[1] == vf))
# ---- parents (half-space lists) ----
def hull_H(pts):
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        n = cross(tuple(b[k] - a[k] for k in range(3)), tuple(c[k] - a[k] for k in range(3)))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(R(x) / g for x in n), R(d) / g)
        if key not in H: H.append(key)
    return H
def to_pts(): return [p for p in itertools.product(*[range(-2, 3)] * 3) if sorted(map(abs, p)) == [0, 1, 2]]
def rd_pts(): return [p for p in itertools.product((-1, 1), repeat=3)] + [tuple(2 * s if i == k else 0 for i in range(3)) for k in range(3) for s in (-1, 1)]
def ed_pts(L):
    P = []
    for p in rd_pts():
        if p[2] > 0: P.append((p[0], p[1], p[2] + L))
        elif p[2] < 0: P.append((p[0], p[1], p[2] - L))
        else: P += [(p[0], p[1], L), (p[0], p[1], -L)]
    return [tuple(R(x) for x in p) for p in P]
def cube_pts(): return list(itertools.product((-1, 1), repeat=3))
def parents():
    """name -> (half-spaces, metric for distances, Gram matrix for Dirichlet, symmetry group)"""
    P = {}
    hexgens = [((0, -1, 0), (1, 1, 0), (0, 0, 1)), ((0, 1, 0), (1, 0, 0), (0, 0, 1)), ((1, 0, 0), (0, 1, 0), (0, 0, -1))]
    G_hex = ((1, R(1, 2), 0), (R(1, 2), 1, 0), (0, 0, 1))
    for h in (R(1, 2), R(3, 4), R(1), R(3, 2)):
        P[f'hexprism h={h}'] = (S.hexprism(h), S.frame_to_real_sq, G_hex, S.closure(hexgens)[0])
    signed = [tuple(tuple(s[i] if perm[i] == j else 0 for j in range(3)) for i in range(3))
              for perm in itertools.permutations(range(3)) for s in itertools.product((-1, 1), repeat=3)]
    def sym(H):
        V, _ = S.parent(H); Vs = set(V)
        return [g for g in signed if set(apply(g, v) for v in V) == Vs]
    for nm, pts in (('truncated octahedron', to_pts()), ('rhombic dodecahedron', rd_pts()), ('elongated dodecahedron L=1', ed_pts(1)),
                    ('elongated dodecahedron L=2', ed_pts(2)), ('cube (control)', cube_pts())):
        H = hull_H([tuple(R(x) for x in p) for p in pts]); P[nm] = (H, S.real_sq16, I3, sym(H))
    g16 = [((0, 1, 0), (1, 0, 0), (0, 0, 1)), ((0, 0, 1), (1, 0, 0), (0, 1, 0)), ((-1, 0, 0), (0, -1, 0), (0, 0, 1))]
    for lam in (R(1), R(1, 2), R(2)):
        H = S.cell16(lam); P[f'16-I stretched {lam}'] = (H, S.real_sq16, I3, sym(H))
    return P
def subgroups(Gs, n):
    subs = set()
    for a in Gs:
        for b in Gs:
            Sg, _ = S.closure([a, b])
            if len(Sg) == n: subs.add(tuple(Sg))
    return [list(s) for s in subs]
def facets(V):
    out = []
    for a, b, c in itertools.combinations(V, 3):
        n = cross(tuple(b[k] - a[k] for k in range(3)), tuple(c[k] - a[k] for k in range(3)))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in V]
        if all(x <= 0 for x in s): out.append((n, d))
        elif all(x >= 0 for x in s): out.append((tuple(-x for x in n), -d))
    return out
def separated(A, B):
    for n, d in facets(A):
        if all(dot(n, p) >= d for p in B): return True
    for n, d in facets(B):
        if all(dot(n, p) >= d for p in A): return True
    return False
def fills_by(Vc, Gs, n):
    """some g of order n in the group whose powers carry the cell to n pieces with pairwise disjoint interiors"""
    for g in Gs:
        pw, k = g, 1
        while pw != I3: pw = mul(pw, g); k += 1
        if k != n: continue
        imgs = [Vc]; pw = g
        for _ in range(n - 1): imgs.append([apply(pw, v) for v in Vc]); pw = mul(pw, g)
        if all(separated(a, b) for a, b in itertools.combinations(imgs, 2)): return True
    return False
TARGETS = {'3113-(12)': ('8-XXX', 50), '2024-28': ('8-XXXVI', 105), '1331-(12)': ('8-XXX reversed', 56)}
NEIGH = {'1034-36': '8-XXIX', '161-28': '8-XXXI', '1214-28': '8-XXXI/8-XVI', '26-52': '8-XXXV', '323-28': '(no row)'}
GW = {}
def init(name, N):
    H, dist, G3, Gs = parents()[name]; V, E = S.parent(H); vol = S.volume(V, S.faces_of(V, H))
    GW.update(name=name, H=H, V=V, E=E, vol=vol, dist=dist, G3=G3, Gs=Gs, NS=S.normals(N))
def record(cells_found, s, F, n, how):
    key = s.split(' ', 2)[2]
    if key in TARGETS or key in NEIGH:
        fe = federico(F)
        cells_found.append((GW['name'], key, n, how, fe[2], fe[3], fe[4]))
def work(i):
    H, V, E, NS, Gs, vol = GW['H'], GW['V'], GW['E'], GW['NS'], GW['Gs'], GW['vol']
    found = []; seen = Counter(); n1 = NS[i]
    if True:   # (a) halves
        Vc = S.cell(H, V, E, [n1])
        if len(Vc) >= 4:
            F = S.faces_of(Vc, H + [(n1, 0)]); s, _ = S.formula(F); seen[('a', s)] += 1
            k = s.split(' ', 2)[2]
            if (k in TARGETS or k in NEIGH) and S.volume(Vc, F) * 2 == vol:
                W = S.cell(H, V, E, [tuple(-x for x in n1)])
                if S.congruent(Vc, W, GW['dist']): record(found, s, F, 2, f'half by {n1}')
    for n2 in NS[i + 1:]:   # (b) pairs
        cells = []
        for s1, s2 in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
            cuts = [tuple(s1 * x for x in n1), tuple(s2 * x for x in n2)]
            Vc = S.cell(H, V, E, cuts)
            if len(Vc) < 4: cells.append(None); continue
            F = S.faces_of(Vc, H + [(c, 0) for c in cuts]); s, _ = S.formula(F); cells.append((Vc, F, s)); seen[('b', s)] += 1
        for c in cells:
            if not c: continue
            k = c[2].split(' ', 2)[2]
            if k not in TARGETS and k not in NEIGH: continue
            v = S.volume(c[0], c[1]); fr = vol / v if v else 0
            if fr == 4 and all(d and S.congruent(c[0], d[0], GW['dist']) for d in cells): record(found, c[2], c[1], 4, f'quarter by {n1}, {n2}')
            elif fr in (3, 6, 8) and fills_by(c[0], Gs, int(fr)): record(found, c[2], c[1], int(fr), f'1/{fr} by {n1}, {n2}')
    return seen, found
def dwork(args):
    Sg, n, M = args; H, G3 = GW['H'], GW['G3']; found = []; seen = Counter()
    for p in itertools.product(range(-M, M + 1), repeat=3):
        if not any(p): continue
        orb = [apply(g, p) for g in Sg]
        if len(set(orb)) < n: continue
        cuts = [apply(G3, tuple(q[k] - p[k] for k in range(3))) for q in orb if q != p]
        Hc = H + [(c, 0) for c in cuts]; Vc = []
        for a, b, c in itertools.combinations(Hc, 3):
            x = solve([a[0], b[0], c[0]], [a[1], b[1], c[1]])
            if x is not None and all(dot(nn, x) <= d for nn, d in Hc) and x not in Vc: Vc.append(x)
        if len(Vc) < 4: continue
        F = S.faces_of(Vc, Hc); s_, _ = S.formula(F); seen[(n, s_)] += 1
        record(found, s_, F, n, f'Dirichlet, subgroup of order {n}, point {p}')
    return seen, found
def dirichlet(name, M, procs):
    init(name, 1); Gs = GW['Gs']; jobs = []; nsub = {}
    for n in (2, 3, 4, 6, 8):
        subs = subgroups(Gs, n); nsub[n] = len(subs); jobs += [(Sg, n, M) for Sg in subs]
    seen = Counter(); found = []
    with Pool(procs, initializer=init, initargs=(name, 1)) as pool:
        for s_, f_ in pool.imap_unordered(dwork, jobs):
            seen.update(s_); found += f_
    return seen, found, nsub
if __name__ == '__main__':
    procs = int(os.environ.get('PROCS', '6')); N = int(os.environ.get('NMAX', '3')); M = int(os.environ.get('MDIR', '2'))
    step1()
    # control: cube eighths
    seen, found, nsub = dirichlet('cube (control)', 2, procs)
    ctrl = any(n == 8 and s.endswith('-8') and s.startswith('F6') for (n, s) in seen)
    print(f'CONTROL cube: Dirichlet subgroups {nsub}; an eighth with F6 (a cube) found: {ctrl}')
    names = [k for k in parents() if not k.startswith('cube')]
    table = []
    for name in names:
        init(name, N)
        with Pool(procs, initializer=init, initargs=(name, N)) as pool:
            res = pool.map(work, range(len(GW['NS'])), chunksize=4)
        seen = Counter(); found = []
        for s_, f_ in res: seen.update(s_); found += f_
        sd, fd, nsub = dirichlet(name, M, procs); found += fd
        oct8 = sorted({k[1].split(' ', 2)[2] for k in list(seen) + list(sd) if k[1].startswith('F8 ')})
        print(f'{name}: cuts {sum(seen.values())} (one and two planes, N = {N}), Dirichlet cells {sum(sd.values())} (subgroups {nsub}, M = {M}); '
              f'octahedral formulas met {oct8}')
        agg = Counter((f[1], f[2], f[4], f[5]) for f in found)
        for (k, n, sy, cx), c in sorted(agg.items()):
            ex = next(f for f in found if (f[1], f[2], f[4], f[5]) == (k, n, sy, cx))
            print(f'   FOUND 1/{n} with {k} ({TARGETS.get(k, (NEIGH.get(k),))[0]}): {c} cells; symmetry {sy}, spanning trees {cx}, Federico {ex[6]}; e.g. {ex[3]}')
        table.append((name, oct8, agg))
    print('HYPOTHESIS TABLE')
    def hit(parent_pred, key, ns):
        return [(nm, n, sy, cx) for nm, _, agg in table if parent_pred(nm) for (k, n, sy, cx) in agg if k == key and n in ns]
    hx = lambda nm: nm.startswith('hexprism'); h16 = lambda nm: nm.startswith('16-I'); oth = lambda nm: not hx(nm) and not h16(nm)
    rows = [('X1 8-XXX = 1/2 of the regular hexagonal prism', hit(hx, '3113-(12)', (2,))),
            ('X2 8-XXX = 1/3, 1/6, 1/8 of it', hit(hx, '3113-(12)', (3, 6, 8))),
            ('X3 8-XXX = 1/4 of TO, RD, elongated dodecahedron or 16-I', hit(lambda nm: not hx(nm), '3113-(12)', (4,))),
            ('X4 8-XXX as 1331-(12) (two digits and F56 changed): 1/4 of the prism', hit(hx, '1331-(12)', (4,))),
            ('X5 a neighbour row copied: 1/4 of the prism with a neighbour formula', [x for k in NEIGH for x in hit(hx, k, (4,))]),
            ('Y1 8-XXXVI = 1/2 of 16-I', hit(h16, '2024-28', (2,))),
            ('Y2 8-XXXVI = 1/3, 1/6, 1/8 of 16-I', hit(h16, '2024-28', (3, 6, 8))),
            ('Y3 8-XXXVI = 1/4 of the prism, TO, RD or elongated dodecahedron', hit(lambda nm: not h16(nm), '2024-28', (4,))),
            ('(any) 3113-(12) or 2024-28 as any found fraction of any parent', hit(lambda nm: True, '3113-(12)', (2, 3, 4, 6, 8)) + hit(lambda nm: True, '2024-28', (2, 3, 4, 6, 8)))]
    for r, h in rows:
        print(f'  {r}: {"FOUND " + str(sorted(set(h))[:6]) if h else "none in the stated space"}')
    print('FINAL ok (hypothesis search complete; controls pass)' if ctrl else 'FINAL FAIL (cube control)')
