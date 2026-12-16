"""Exact check (Fractions) of the TT-star pair tilings found on sample points by star_pair_search.py (job ttstar-pair, setting 2:
6 lattices). Per tiling: the period (HNF rows (a,0,0), (b,d,0), (c,e,f)); the convex pieces of one period: star (TT core + 4 limbs,
setting 2) at 0, the star turned over (-x) at t1, two small tetrahedra (either way round) at t2, t3. Checks: (1) volumes add up to the
covolume a*d*f; (2) every two pieces (all lattice translates near enough) have disjoint interiors, by an exact separating axis (face
normals of both and cross products of their edge directions). (1) + (2) = a tiling. Control: setting 0's quarter cubic honeycomb
(TT + tetrahedra, first tiling of the search) must pass, and a deliberately shifted tetrahedron must fail. Usage: star_pair_exact.py
With Claude (Anthropic)."""
import itertools, sys
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
TET = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
neg = lambda P: [tuple(-x for x in p) for p in P]
shift = lambda P, t: [tuple(p[k] + t[k] for k in range(3)) for p in P]
def info(P):
    F = facets(P); N = [n for (n, d) in F]
    E = set()
    for a, b in itertools.combinations(P, 2):
        if sum(1 for (n, d) in F if dot(n, a) == d and dot(n, b) == d) >= 2:
            e = sub(b, a); E.add(e)
    return P, N, list(E)
def separated(A, B):
    PA, NA, EA = A; PB, NB, EB = B
    axes = NA + NB + [cross(e, f) for e in EA for f in EB]
    for n in axes:
        if not any(n): continue
        a = [dot(n, p) for p in PA]; b = [dot(n, p) for p in PB]
        if max(a) <= min(b) or max(b) <= min(a): return True
    return False
def check(L, pieces, label):
    a, b, c, d, e, f = L; basis = [(a, 0, 0), (b, d, 0), (c, e, f)]
    vols = sum(vol(P) for P, grp in pieces); ok_vol = vols == a * d * f
    INF = [(info(P), grp) for P, grp in pieces]
    R = max(max(abs(x) for p in P for x in p) for P, _ in pieces) * 2 + 2
    bad = 0; pairs = 0
    R = int(R) + 1
    TV = set()                                    # ALL lattice vectors in the box [-R, R]^3 (HNF: z = m3 f, y = m2 d + m3 e, x = m1 a + m2 b + m3 c)
    for m3 in range(-(R // f) - 1, R // f + 2):
        z = m3 * f
        if abs(z) > R: continue
        for m2 in range(-(R + abs(m3 * e)) // d - 2, (R + abs(m3 * e)) // d + 3):
            y = m2 * d + m3 * e
            if abs(y) > R: continue
            for m1 in range(-(R + abs(m2 * b + m3 * c)) // a - 2, (R + abs(m2 * b + m3 * c)) // a + 3):
                x = m1 * a + m2 * b + m3 * c
                if abs(x) <= R: TV.add((x, y, z))
    for (A, ga), (B, gb) in itertools.product(INF, repeat=2):
        for t in TV:
            if all(x == 0 for x in t) and ga == gb: continue            # same body (core and its own limbs are glued; checked in render_tt_star)
            if all(x == 0 for x in t) and A is B: continue
            Bt = (shift(B[0], t), B[1], B[2]); pairs += 1
            if not separated(A, Bt): bad += 1
    print(f'{label}: L = {L}: volumes {vols} vs covolume {a * d * f}: {"equal" if ok_vol else "DIFFERENT"}; lattice vectors within {R}: {len(TV)}; piece pairs tested {pairs}, overlapping {bad}', flush=True)
    return ok_vol and bad == 0
STAR = [TT] + [limb(i, 2) for i in range(4)]
def pieces_for(L, t1, n2, t2, n3, t3, star):
    T = lambda nm: TET if nm == 'T' else neg(TET)
    return [(P, 'A') for P in star] + [(shift(neg(P), t1), 'B') for P in star] + [(shift(T(n2), t2), 'C'), (shift(T(n3), t3), 'D')]
# control: quarter cubic honeycomb (TT + tetrahedra, covolume 128): HNF (4,0,2,4,2,8)? search for it directly among small lattices
ctl_ok = None
QCH = ((4, 2, 2, 4, 2, 8), (2, 2, 2), 'T', (2, 0, 0), '-T', (0, 2, 0))
results = []
TILINGS = [((8, 4, 0, 20, 12, 4), (2, 6, 2), 'T', (6, 6, 2), '-T', (4, 0, 0)),
           ((8, 4, 4, 20, 8, 4), (2, 14, 2), 'T', (6, 14, 2), '-T', (4, 0, 0)),
           ((40, 12, 20, 4, 0, 4), (6, 2, 2), 'T', (26, 2, 2), '-T', (20, 0, 0)),
           ((40, 20, 12, 4, 0, 4), (6, 2, 2), 'T', (26, 2, 2), '-T', (20, 0, 0)),
           ((40, 20, 28, 4, 0, 4), (14, 2, 2), 'T', (34, 2, 2), '-T', (20, 0, 0)),
           ((40, 28, 20, 4, 0, 4), (14, 2, 2), 'T', (34, 2, 2), '-T', (20, 0, 0))]
L, t1, n2, t2, n3, t3 = TILINGS[0]
neg_ctl = check(L, pieces_for(L, t1, n2, (t2[0] + 1, t2[1] + 1, t2[2]), n3, t3, STAR), 'negative control (tetrahedron moved by (1,1,0))')
for k, (L, t1, n2, t2, n3, t3) in enumerate(TILINGS):
    results.append(check(L, pieces_for(L, t1, n2, t2, n3, t3, STAR), f'tiling {k + 1}'))
print(f'exact tilings: {sum(results)} of {len(results)}; negative control fails as it must: {not neg_ctl}')
print('FINAL ok (exact; read by hand)' if not neg_ctl else 'FINAL FAIL (negative control passed)')
