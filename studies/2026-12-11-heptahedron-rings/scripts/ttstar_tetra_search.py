"""DICTO 16 Dec 2026 (pyrochlore idea), TT-core star: it cannot fill space alone (Dehn invariant -6s (x) alpha), so search periodic tilings
by the star together with ONE small regular tetrahedron of the core's edge per star (Dehn invariants cancel; volumes 952/3 + 8/3 = 320).
Periods: every lattice inside D3 (integer vectors with even coordinate sum: they keep the planes +-x+-y+-z = odd that carry every face)
of covolume 320; tetrahedron either way round, at every offset in D3 mod the periods. Test on sample points (1/16 + Z/8)^3: star and
tetrahedron points together must meet each class mod the periods exactly once. Usage: ttstar_tetra_search.py SETTING [limit].
With Claude (Anthropic)."""
import sys, time, itertools, numpy as np
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
SET = int(sys.argv[1]); LIMIT = int(sys.argv[2]) if len(sys.argv) > 2 else 10 ** 9
def samples(parts, R=9):
    vals = (np.arange(-8 * R, 8 * R) * 2 + 1) / 16.0
    X, Y, Z = np.meshgrid(vals, vals, vals, indexing='ij'); P = np.c_[X.ravel(), Y.ravel(), Z.ravel()]; m_all = np.zeros(len(P), bool)
    for Q in parts:
        m = np.ones(len(P), bool)
        for n, d in facets(Q): m &= P @ np.array(n, float) < float(d)
        m_all |= m
    return np.rint(P[m_all] * 16).astype(np.int64)
S = samples([TT] if SET == 0 else [TT] + [limb(i, SET) for i in range(4)])   # SET 0 = control: TT core alone + tetrahedron (quarter cubic honeycomb, covolume 64)
VOLP = 64 if SET == 0 else 320
TET = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
T1 = samples([TET], 3); T2 = -T1
print(f'setting {SET}: star {len(S)} sample points, tetrahedron {len(T1)}; together {len(S) + len(T1)} (a tiling needs exactly {VOLP * 512})', flush=True)
def hnfs(Nn):
    for a in range(1, Nn + 1):
        if Nn % a: continue
        for d in range(1, Nn // a + 1):
            if (Nn // a) % d: continue
            f = Nn // a // d
            for b in range(a):
                for c in range(a):
                    for e in range(d):
                        if (a % 2 == 0) and ((b + d) % 2 == 0) and ((c + e + f) % 2 == 0): yield a, b, c, d, e, f
def reduce(P, L):
    a, b, c, d, e, f = [16 * x for x in L]; P = P.copy()
    k = np.floor_divide(P[:, 2], f); P[:, 0] -= k * c; P[:, 1] -= k * e; P[:, 2] -= k * f
    k = np.floor_divide(P[:, 1], d); P[:, 0] -= k * b; P[:, 1] -= k * d
    P[:, 0] = np.mod(P[:, 0], a); return P
def key(P): return (P[:, 0] * 16384 + P[:, 1]) * 16384 + P[:, 2]
t0 = time.time(); tested = packs = 0; found = []
if len(S) + len(T1) == VOLP * 512:
    for L in hnfs(VOLP):
        tested += 1
        if tested > LIMIT: break
        k1 = key(reduce(S, L)); u1 = np.unique(k1)
        if len(u1) != len(S): continue
        packs += 1; a, b, c, d, e, f = L
        for nm, T in (('tetrahedron as given', T1), ('tetrahedron turned over', T2)):
            for i, j, k in itertools.product(range(a), range(d), range(f)):
                if (i + j + k) % 2: continue
                k2 = key(reduce(T + 16 * np.array([i, j, k]), L))
                if len(np.unique(k2)) == len(T) and not np.isin(k2, u1).any(): found.append((L, nm, (i, j, k)))
        if time.time() - t0 > 3600 * 5: print('TIME CAP'); break
print(f'{tested} period lattices in D3 tested in {time.time() - t0:.0f} s; lattices packing the star: {packs}; tilings found: {len(found)}')
for x in found[:20]: print('  TILING', x)
print('FINAL ok (search ran; result above)' if tested else 'FINAL FAIL: sample counts do not add up (no tiling possible on these samples)')
