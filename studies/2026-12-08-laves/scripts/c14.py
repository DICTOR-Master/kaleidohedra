# Laves C14 (MgZn2), ideal geometry, P6_3/mmc (DICTO stage 1). With Claude (Anthropic). Float.
# Ideal: c/a = sqrt(8/3); Mg 4f (1/3, 2/3, z) z = 1/16; Zn 2a (0, 0, 0); Zn 6h (x, 2x, 1/4) x = -1/6. Checks: Mg-Mg, Zn-Zn, Mg-Zn nearest
# distances equal C15's ratios (a_cubic sqrt3/4, sqrt2/4, sqrt11/8 with a_hex = a_cubic/sqrt2), counts 4 Mg + 8 Zn per cell. Then cells and
# heptahedra as c15.py, by Wyckoff site (Zn 2a and 6h are different sites).
import itertools, numpy as np
exec(open('c15.py').read().split('F = [np.array')[0])
from scipy.spatial import HalfspaceIntersection
a = 1.0; c = (8 / 3) ** .5 * a; A1 = np.array([a, 0, 0]); A2 = np.array([-a / 2, a * 3 ** .5 / 2, 0]); A3 = np.array([0, 0, c])
fr = lambda x, y, z: x * A1 + y * A2 + z * A3
def orbit_4f(z): return [fr(1/3, 2/3, z), fr(2/3, 1/3, -z), fr(2/3, 1/3, .5 + z), fr(1/3, 2/3, .5 - z)]
def orbit_6h(x): return [fr(x, 2*x, .25), fr(-2*x, -x, .25), fr(x, -x, .25), fr(-x, -2*x, .75), fr(2*x, x, .75), fr(-x, x, .75)]
Mg = orbit_4f(1 / 16); Zn2a = [fr(0, 0, 0), fr(0, 0, .5)]; Zn6h = orbit_6h(-1 / 6)
def tile(P, R=2): return np.array([p + i * A1 + j * A2 + k * A3 for p in P for i in range(-R, R + 1) for j in range(-R, R + 1) for k in range(-R, R + 1)])
TM, TZ = tile(Mg), tile(Zn2a + Zn6h); P = np.vstack([TM, TZ])
def nn(x, Q): d = np.linalg.norm(Q - x, axis=1); return d[d > 1e-9].min()
ac = a * 2 ** .5
dm, dz, dmz = nn(Mg[0], TM), min(nn(z, TZ) for z in Zn2a + Zn6h), min(nn(m, TZ) for m in Mg)
ok = abs(dm - ac * 3 ** .5 / 4) < 1e-6 and abs(dz - ac * 2 ** .5 / 4) < 1e-6 and abs(dmz - ac * 11 ** .5 / 8) < 1e-6
print(f'nearest Mg-Mg {dm:.6f} (C15 {ac*3**.5/4:.6f}), Zn-Zn {dz:.6f} ({ac*2**.5/4:.6f}), Mg-Zn {dmz:.6f} ({ac*11**.5/8:.6f}): {ok}')
def cell2(x):
    Q = P[(np.linalg.norm(P - x, axis=1) < 1.4) & (np.linalg.norm(P - x, axis=1) > 1e-9)] - x; nn_ = np.linalg.norm(Q, axis=1); N = Q / nn_[:, None]; d = nn_ / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); Fs = []
    for n, h in zip(N, d):
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); Fs.append(on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))])
    return Fs
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 7) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
allk = set()
for name, x in (('Mg 4f', Mg[0]), ('Zn 2a', Zn2a[0]), ('Zn 6h', Zn6h[0])):
    Fs = cell2(x); T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in Fs for k in range(len(f))]
    ks = {kind(t) for t in T}; allk |= ks; sizes = sorted(len(f) for f in Fs)
    print(f'{name}: {len(Fs)} faces {dict((s, sizes.count(s)) for s in sorted(set(sizes)))}; {len(T)} heptahedra in {len(ks)} kinds')
print(f'C14 altogether: {len(allk)} heptahedron kinds')
print('FINAL ok' if ok else 'FINAL FAIL (geometry check)')
