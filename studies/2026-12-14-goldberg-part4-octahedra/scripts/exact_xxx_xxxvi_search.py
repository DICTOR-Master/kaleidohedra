"""Part IV (23 Dec 2026): systematic EXACT search for Goldberg's 8-XXX and 8-XXXVI by cuts through the parents' centres.

Goldberg 1981, Section 5 and table: 8-XXX "F50, 18 edges, 3113-(12), 1/4 of regular hexagonal prism"; 8-XXXVI "F105, 16 edges,
2024-28, 1/4 of the 16-faced space-filler, 1/2 of the 11-faced space-filler". Every symmetry axis of either parent passes through
its centre, so "planes through the symmetry axes or the centre" are the planes through the centre O.

Search space (stated exactly; every computation in exact rational arithmetic):
  8-XXX:   the regular hexagonal prism (circumradius 1, |z| <= h) in the triangular frame x = u + v/2, y = (sqrt3/2) v of its base,
           where it has rational corners (face formulas, volumes in ratio and incidences are the same in the frame); heights h in
           HX; the planes n . (u, v, z) = 0 with n a primitive integer vector, max |n_i| <= N (both signs identified);
  8-XXXVI: 16-I as exact_16i.py (volume 64) and its stretches along the normal (1, 1, 1) of a hexagonal face by the factors in LAMS
           (Goldberg 1979 [8]: "if it is stretched or compressed in a direction normal to a hexagonal face, it remains a
           space-filling polyhedron"); planes n . x = 0 through its centre, n primitive integer, max |n_i| <= N.
  For every unordered pair of distinct planes, each of the four cells P cap {s1 n1.x <= 0} cap {s2 n2.x <= 0}: corners (parent corners
  kept, parent edges cut by one plane, parent faces meeting the line of both planes), faces (planes holding three non-collinear
  corners), edges, the face-vertex formula. Hits: cells with Goldberg's formula (3113-(12), resp. 2024-28). For each hit: its
  volume against a quarter of the parent, whether its four cells are congruent (exact distance-matrix isometry in real space), the
  Federico data (p4fed.py), and (8-XXXVI) whether one of its planes halves the parent into eleven-faced parts.
Output: counts per parent member; every hit; FINAL ok when the search ran to the end (a search with no hit is a result, not a
failure); controls: 8-XXXIII (224-36) and 8-XXXIV (125-44) must be found as quarters of 16-I by the planes of exact_16i.py, and
the quarter 2204-1(10) (8-XXIV-like) by two perpendicular planes through the axis of the hexagonal prism.
With Claude (Anthropic)."""
import sys, os, itertools, math
from fractions import Fraction as R
from collections import Counter
from multiprocessing import Pool
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
from p4fed import federico
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def solve(A, b):
    D = det3(*A)
    if D == 0: return None
    return tuple(R(det3(*[[b[i] if j == k else A[i][j] for j in range(3)] for i in range(3)]), D) for k in range(3))
def parent(H):
    V = []
    for a, b, c in itertools.combinations(H, 3):
        x = solve([a[0], b[0], c[0]], [a[1], b[1], c[1]])
        if x is not None and all(dot(n, x) <= d for n, d in H) and x not in V: V.append(x)
    inc = {v: frozenset(i for i, (n, d) in enumerate(H) if dot(n, v) == d) for v in V}
    E = [(p, q) for p, q in itertools.combinations(V, 2) if len(inc[p] & inc[q]) >= 2]
    return V, E
def cell(H, V, E, cuts):
    """corners of P cap {n.x <= 0 : n in cuts} (cuts through the origin)"""
    out = set(v for v in V if all(dot(n, v) <= 0 for n in cuts))
    for i, n in enumerate(cuts):
        for p, q in E:
            sp, sq = dot(n, p), dot(n, q)
            if (sp < 0 < sq) or (sq < 0 < sp):
                t = sp / (sp - sq); x = tuple(p[k] + t * (q[k] - p[k]) for k in range(3))
                if all(dot(m, x) <= 0 for j, m in enumerate(cuts) if j != i): out.add(x)
    if len(cuts) == 2:
        for m, d in H:
            x = solve([cuts[0], cuts[1], m], [0, 0, d])
            if x is not None and all(dot(mm, x) <= dd for mm, dd in H): out.add(x)
    return list(out)
def faces_of(Vc, planes):
    F = []
    for n, d in planes:
        on = [v for v in Vc if dot(n, v) == d]
        if len(on) < 3: continue
        a = on[0]; ok = any(any(cross(tuple(b[k] - a[k] for k in range(3)), tuple(c[k] - a[k] for k in range(3)))) for b, c in itertools.combinations(on[1:], 2))
        if ok:
            fs = frozenset(on)
            if fs not in F: F.append(fs)
    return F
def formula(F):
    E = {frozenset(e) for f in F for e in itertools.combinations(f, 2) if sum(1 for g in F if e[0] in g and e[1] in g) == 2}
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in F); dg = Counter(deg.values())
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1)) if C else '-'
    return f'F{len(F)} E{len(E)} {fmt(fs)}-{fmt(dg)}', E
def volume(Vc, F):
    c = tuple(sum(v[k] for v in Vc) / len(Vc) for k in range(3)); vol = R(0)
    for f in F:
        f = list(f); fc = tuple(sum(v[k] for v in f) / len(f) for k in range(3))
        a = tuple(f[0][k] - fc[k] for k in range(3))
        nrm = next(cross(a, tuple(g[k] - fc[k] for k in range(3))) for g in f[1:] if any(cross(a, tuple(g[k] - fc[k] for k in range(3)))))
        w = cross(nrm, a)
        f.sort(key=lambda p: math.atan2(float(dot(tuple(p[k] - fc[k] for k in range(3)), w)), float(dot(tuple(p[k] - fc[k] for k in range(3)), a))))
        for i in range(len(f)):
            vol += abs(det3(tuple(fc[k] - c[k] for k in range(3)), tuple(f[i][k] - c[k] for k in range(3)), tuple(f[(i + 1) % len(f)][k] - c[k] for k in range(3)))) / 6
    return vol
def normals(N):
    out = []
    for n in itertools.product(range(-N, N + 1), repeat=3):
        if not any(n) or math.gcd(*[abs(x) for x in n]) != 1: continue
        if tuple(-x for x in n) in out: continue
        out.append(n)
    return out
# ---- parents ----
def hexprism(h):   # triangular frame: hexagon corners (1,0),(0,1),(-1,1),(-1,0),(0,-1),(1,-1); side lines u<=1, v<=1, u+v<=1 and negatives
    return [((1, 0, 0), R(1)), ((-1, 0, 0), R(1)), ((0, 1, 0), R(1)), ((0, -1, 0), R(1)), ((1, 1, 0), R(1)), ((-1, -1, 0), R(1)),
            ((0, 0, 1), R(h)), ((0, 0, -1), R(h))]
def frame_to_real_sq(p, q):   # squared real distance between frame points (x = u + v/2, y = (sqrt3/2) v): exact rational
    du, dv, dz = p[0] - q[0], p[1] - q[1], p[2] - q[2]
    return (du + dv / 2) ** 2 + R(3, 4) * dv * dv + dz * dz
def cell16(lam):
    T = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
    pts = []
    for i, A in enumerate(T):
        for j, B in enumerate(T):
            if i != j: pts.append(tuple(R(2 * a + b, 3) for a, b in zip(A, B)))
    pts += [(R(2), R(2), R(2)), (R(2), R(-2), R(-2)), (R(-2), R(2), R(-2)), (R(-2), R(-2), R(2))]
    # stretch along (1,1,1) by lam: x -> x + (lam - 1) (x.(1,1,1)/3) (1,1,1)
    pts = [tuple(x + (lam - 1) * sum(p) / 3 for x in p) for p in pts]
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
def real_sq16(p, q): return sum((a - b) ** 2 for a, b in zip(p, q))
def congruent(A, B, dist):
    """an isometry (any) carrying corner set A onto B: backtracking on the exact distance matrices"""
    if len(A) != len(B): return False
    n = len(A); DA = [[dist(A[i], A[j]) for j in range(n)] for i in range(n)]; DB = [[dist(B[i], B[j]) for j in range(n)] for i in range(n)]
    def bt(m):
        i = len(m)
        if i == n: return True
        for j in range(n):
            if j not in m and all(DA[i][k] == DB[j][m[k]] for k in range(i)):
                if bt(m + [j]): return True
        return False
    return bt([])
# ---- worker ----
G = {}
def init(kind, param, want, N):
    H = hexprism(param) if kind == 'xxx' else cell16(param)
    V, E = parent(H); Fp = faces_of(V, H); vol = volume(V, Fp)
    G.update(kind=kind, H=H, V=V, E=E, vol=vol, want=want, NS=normals(N), dist=frame_to_real_sq if kind == 'xxx' else real_sq16)
def work(i):
    H, V, E, NS, want = G['H'], G['V'], G['E'], G['NS'], G['want']
    hits = []; counts = Counter(); n1 = NS[i]
    for n2 in NS[i + 1:]:
        cells = []
        for s1, s2 in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
            cuts = [tuple(s1 * x for x in n1), tuple(s2 * x for x in n2)]
            Vc = cell(H, V, E, cuts)
            if len(Vc) < 4: cells.append(None); continue
            F = faces_of(Vc, H + [(c, 0) for c in cuts]); s, _ = formula(F)
            cells.append((Vc, F, s)); counts[s] += 1
        for k, c in enumerate(cells):
            if c and c[2].endswith(want):
                vol = volume(c[0], c[1])
                quarter = vol * 4 == G['vol']
                cong = quarter and all(d and congruent(c[0], d[0], G['dist']) for d in cells)
                hits.append((n1, n2, k, c[2], str(vol), quarter, cong, federico(c[1])[:4]))
    return counts, hits
def run(kind, param, want, N, procs):
    init(kind, param, want, N); NS = G['NS']
    tot = Counter(); hits = []
    with Pool(procs, initializer=init, initargs=(kind, param, want, N)) as pool:
        for j, (c, h) in enumerate(pool.imap_unordered(work, range(len(NS)), chunksize=1)):
            tot.update(c); hits += h
            if j % max(1, len(NS) // 10) == 0: print(f'PROGRESS {j / len(NS):.2f} {kind} {param}', flush=True)
    return tot, hits, len(NS), G['vol']
if __name__ == '__main__':
    procs = int(os.environ.get('PROCS', '10')); N = int(os.environ.get('NMAX', '3'))
    # controls first
    init('16i', R(1), '', 1)
    H, V, E = G['H'], G['V'], G['E']
    def one(cuts):
        Vc = cell(H, V, E, cuts); F = faces_of(Vc, H + [(c, 0) for c in cuts]); return formula(F)[0], volume(Vc, F)
    c34 = one([(-1, 0, 0), (0, -1, 0)]); c33 = one([(-1, 0, 0), (0, 1, 1)])
    init('xxx', R(1), '', 1); H, V, E = G['H'], G['V'], G['E']
    cx = one([(1, 0, 0), (0, 1, 0)])
    print(f'controls: 16-I x >= 0 cap y >= 0: {c34} (8-XXXIV 125-44, volume 16); x >= 0 cap y + z <= 0: {c33} (8-XXXIII 224-36, volume 16); (information: hexagonal prism, frame u <= 0 cap v <= 0, a 60-degree wedge: {cx})')
    ctrl = c34[0].endswith('125-44') and c34[1] == 16 and c33[0].endswith('224-36') and c33[1] == 16
    HX = [R(1, 4), R(1, 2), R(3, 4), R(1), R(3, 2), R(2), R(3)]
    LAMS = [R(1), R(1, 3), R(1, 2), R(2, 3), R(3, 2), R(2), R(3)]
    allhits = []
    for h in HX:
        tot, hits, nn, vol = run('xxx', h, '3113-(12)', N, procs)
        oct8 = sum(v for k, v in tot.items() if k.startswith('F8 '))
        print(f'8-XXX search, hexagonal prism h = {h} (volume {vol} in frame units): {nn} planes, {nn * (nn - 1) // 2} pairs, {sum(tot.values())} cells, '
              f'{oct8} octahedral cells in {len([k for k in tot if k.startswith("F8 ")])} formulas; cells with 3113-(12): {len(hits)}')
        print('   octahedral formulas met:', sorted({k.split(' ', 2)[2] for k in tot if k.startswith('F8 ')}))
        for x in hits: print('   HIT', x)
        allhits += [('xxx', h) + x for x in hits]
    for lam in LAMS:
        tot, hits, nn, vol = run('16i', lam, '2024-28', N, procs)
        oct8 = sum(v for k, v in tot.items() if k.startswith('F8 '))
        print(f'8-XXXVI search, 16-I stretched by {lam} along (1,1,1) (volume {vol}): {nn} planes, {nn * (nn - 1) // 2} pairs, {sum(tot.values())} cells, '
              f'{oct8} octahedral cells; cells with 2024-28: {len(hits)}')
        print('   octahedral formulas met:', sorted({k.split(' ', 2)[2] for k in tot if k.startswith('F8 ')}))
        for x in hits: print('   HIT', x)
        allhits += [('16i', lam) + x for x in hits]
        init('16i', lam, '', N); H, V, E = G['H'], G['V'], G['E']; halves = Counter()
        for n in G['NS']:
            Vc = cell(H, V, E, [n]); F = faces_of(Vc, H + [(n, 0)]); halves[formula(F)[0]] += 1
        print('   halves by one plane with eleven faces:', {k: v for k, v in halves.items() if k.startswith('F11 ')})
    good = [x for x in allhits if x[7] and x[8]]
    print(f'SUMMARY: hits with the formula {len(allhits)}; quarters of the parent among them {sum(1 for x in allhits if x[7])}; '
          f'quarters with all four cells congruent {len(good)}')
    for x in good: print('   CONGRUENT QUARTER', x)
    print('FINAL ok (search complete)' if ctrl else 'FINAL FAIL (controls)')

# ---- second search (23 Dec): Dirichlet cells of the four images of a point under every subgroup of order 4 of the parent's
# symmetry group (the cells of the four images always tile the parent: they are disjoint and cover it, being the Voronoi cells of
# an orbit), as Section 6 of the paper describes, now with exact arithmetic, a grid of points and the grid of heights.
def closure(gens):
    I = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); Gs = {I}; frontier = [I]
    mul = lambda A, B: tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
    while frontier:
        nf = []
        for A in frontier:
            for B in gens:
                C = mul(A, B)
                if C not in Gs: Gs.add(C); nf.append(C)
        frontier = nf
    return sorted(Gs), mul
def order4_subgroups(Gs, mul):
    I = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); subs = set()
    for a in Gs:
        for b in Gs:
            S, _ = closure([a, b])
            if len(S) == 4: subs.add(tuple(S))
    return [list(s) for s in subs]
def apply(M, p): return tuple(sum(M[i][k] * p[k] for k in range(3)) for i in range(3))
def dirichlet_search(kind, param, want, M, G3):
    if kind == 'xxx':
        H = hexprism(param); gens = [((0, -1, 0), (1, 1, 0), (0, 0, 1)), ((0, 1, 0), (1, 0, 0), (0, 0, 1)), ((1, 0, 0), (0, 1, 0), (0, 0, -1))]
    else:
        H = cell16(param); gens = [((0, 1, 0), (1, 0, 0), (0, 0, 1)), ((0, 0, 1), (1, 0, 0), (0, 1, 0)), ((-1, 0, 0), (0, -1, 0), (0, 0, 1))]
    Gs, mul = closure(gens); V, E = parent(H); volP = volume(V, faces_of(V, H))
    # the group must keep the parent
    assert all(set(apply(g, v) for v in V) == set(V) for g in Gs), 'group does not keep the parent'
    subs = order4_subgroups(Gs, mul); I = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    tot = Counter(); hits = []
    for S in subs:
        for p in itertools.product(range(-M, M + 1), repeat=3):
            if not any(p): continue
            orb = [apply(g, p) for g in S]
            if len(set(orb)) < 4: continue
            cuts = []
            for q in orb:
                if q == p: continue
                w = tuple(q[k] - p[k] for k in range(3)); cuts.append(apply(G3, w))   # (q - p)^T G x <= 0
            Hc = H + [(c, 0) for c in cuts]
            Vc = []
            for a, b, c in itertools.combinations(Hc, 3):
                x = solve([a[0], b[0], c[0]], [a[1], b[1], c[1]])
                if x is not None and all(dot(n, x) <= d for n, d in Hc) and x not in Vc: Vc.append(x)
            if len(Vc) < 4: continue
            F = faces_of(Vc, Hc); s, _ = formula(F); tot[s] += 1
            if s.endswith(want):
                vol = volume(Vc, F); hits.append((S.index(I), p, s, str(vol), vol * 4 == volP, federico(F)[:4]))
    return len(Gs), len(subs), tot, hits, volP
if __name__ == '__main__':
    Mx = int(os.environ.get('MDIR', '4'))
    G_hex = ((1, R(1, 2), 0), (R(1, 2), 1, 0), (0, 0, 1)); G_id = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
    nd = 0
    for h in [R(1, 4), R(1, 3), R(1, 2), R(2, 3), R(3, 4), R(1), R(5, 4), R(3, 2), R(2), R(3)]:
        ng, ns, tot, hits, volP = dirichlet_search('xxx', h, '3113-(12)', Mx, G_hex)
        print(f'Dirichlet, hexagonal prism h = {h}: group of order {ng}, {ns} subgroups of order 4, {sum(tot.values())} cells; '
              f'octahedral formulas {sorted({k.split(" ", 2)[2] for k in tot if k.startswith("F8 ")})}; cells with 3113-(12): {len(hits)}')
        for x in hits[:12]: print('   HIT', x)
        nd += len(hits)
    ng, ns, tot, hits, volP = dirichlet_search('16i', R(1), '2024-28', Mx, G_id)
    print(f'Dirichlet, 16-I: group of order {ng}, {ns} subgroups of order 4, {sum(tot.values())} cells; '
          f'octahedral formulas {sorted({k.split(" ", 2)[2] for k in tot if k.startswith("F8 ")})}; cells with 2024-28: {len(hits)}')
    for x in hits[:12]: print('   HIT', x)
    print(f'FINAL ok (Dirichlet search complete; hits {nd + len(hits)})')
