"""DICTO 16 Dec 2026: "search for an off-grid interlock perhaps some sharing arrangement like pyrochlore". Star A and star B
(render_tet_star.py; corners integer; every face in a plane x_i = k or +-x+-y+-z = k, k integer). Periodic tilings searched:
  n = 1: copies by translation only (lattice tilings), periods = every sublattice of Z^3 of index 64 (= star volume);
  n = 2: two copies per period, the second either the same way up or turned over (-x: the pyrochlore 'up and down' pair), periods = every
         sublattice of index 128, offset = every integer vector mod the periods.
Test on sample points L = (1/16 + Z/8)^3 (no point on any of those planes; every translation by Z^3 and the inversion keep L): a set of
stars tiles iff their sample points meet each class of L mod the periods exactly once. Candidates are then to be checked exactly.
Usage: star_interlock.py MODE N [limit]. With Claude (Anthropic)."""
import sys, time, itertools, numpy as np
exec(open('render_tet_star.py').read().split('vTO = vol(TO)')[0])
MODE, N = sys.argv[1], int(sys.argv[2]); LIMIT = int(sys.argv[3]) if len(sys.argv) > 3 else 10 ** 9
parts = [TO] if MODE == 'TO' else [TO] + [arm(n, MODE) for n in NS]   # MODE TO = control (TO tiles by the bcc lattice, index 32)
VOL = 32 if MODE == 'TO' else 64
Hs = [[(np.array(n, float), float(d)) for (n, d) in facets(P)] for P in parts]
g = np.arange(-6.5, 6.5, 0.125) + 0.0625 - 0.0625     # values 1/16 + k/8 ... build properly below
vals = (np.arange(-56, 56) * 2 + 1) / 16.0            # 1/16 + k/8 for k in -56..55: covers [-7, 7]
X, Y, Z = np.meshgrid(vals, vals, vals, indexing='ij'); Pts = np.c_[X.ravel(), Y.ravel(), Z.ravel()]
inside = np.zeros(len(Pts), bool)
for H in Hs:
    m = np.ones(len(Pts), bool)
    for n, d in H: m &= Pts @ n < d
    inside |= m
S = np.rint(Pts[inside] * 16).astype(np.int64)        # odd integers, units of 1/16
assert len(S) == VOL * 512, len(S)                     # volume 64 x 512 sample points per unit volume
print(f'star {MODE}: {len(S)} sample points (= volume x 512, volume check ok)', flush=True)
def hnfs(Nn):
    for a in range(1, Nn + 1):
        if Nn % a: continue
        for d in range(1, Nn // a + 1):
            if (Nn // a) % d: continue
            f = Nn // a // d
            for b in range(a):
                for c in range(a):
                    for e in range(d):
                        yield a, b, c, d, e, f
def reduce(P, L):   # canonical reps of points (units 1/16) modulo the lattice with basis (a,0,0), (b,d,0), (c,e,f) (units 1)
    a, b, c, d, e, f = [16 * x for x in L]; P = P.copy()
    k = np.floor_divide(P[:, 2], f); P[:, 0] -= k * c; P[:, 1] -= k * e; P[:, 2] -= k * f
    k = np.floor_divide(P[:, 1], d); P[:, 0] -= k * b; P[:, 1] -= k * d
    P[:, 0] = np.mod(P[:, 0], a); return P
def key(P): return (P[:, 0] * 4096 + P[:, 1]) * 4096 + P[:, 2]
t0 = time.time(); tested = packs = 0; found = []
if N == 1:
    for L in hnfs(VOL):
        tested += 1
        if tested > LIMIT: break
        if len(np.unique(key(reduce(S, L)))) == len(S): found.append(L)
else:
    for L in hnfs(2 * VOL):
        tested += 1
        if tested > LIMIT: break
        k1 = key(reduce(S, L)); u1 = np.unique(k1)
        if len(u1) != len(S): continue
        packs += 1
        a, b, c, d, e, f = L
        for second, Q in (('same way up', S), ('turned over', -S)):
            for i, j, k in itertools.product(range(a), range(d), range(f)):
                t = i * np.array([a, 0, 0]) * 0 + np.array([i, j, k]) * 16
                k2 = key(reduce(Q + t, L))
                if len(np.unique(k2)) == len(Q) and not np.isin(k2, u1, assume_unique=False).any():
                    found.append((L, second, (i, j, k)))
        if time.time() - t0 > 3600 * 6: break
    print(f'lattices packing one star: {packs}')
print(f'{tested} period lattices tested in {time.time() - t0:.0f} s; tilings found: {len(found)}')
for x in found[:20]: print('  TILING', x)
print('FINAL ok (search ran; result above)')
