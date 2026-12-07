# Twisted bilayer graphene as a Network-Frustruus (DICTO 7 Dec 2026 queue: "twisted bilayer graphene moire"). With Claude (Anthropic). Float.
# (1) Commensurate twist angles (classical: Lopes dos Santos, Peres, Castro Neto 2007): cos(theta) = (3m^2 + 3m + 1/2)/(3m^2 + 3m + 1) for
#     the r = 1 family, with N = 4(3m^2 + 3m + 1) atoms per moire cell; listed near the magic angle (~1.05 deg; Bistritzer and MacDonald 2011).
# (2) Rooms: for atoms of layer A in a growing patch, the local environment = positions of the nearest layer-B atoms relative to the A atom
#     (rounded); count distinct environments. Generic angle: should grow with the patch; commensurate angle: bounded. Control: theta = 0 gives 2.
import numpy as np
a1, a2 = np.array([1, 0.]), np.array([.5, 3 ** .5 / 2]); basis = [np.zeros(2), (a1 + a2) / 3]
def layer(R, th=0.0):
    c, s = np.cos(th), np.sin(th); M = np.array([[c, -s], [s, c]]); P = []
    for i in range(-R, R + 1):
        for j in range(-R, R + 1):
            for b in basis: P.append(M @ (i * a1 + j * a2 + b))
    return np.array(P)
def rooms(th, R, k=3, dec=3):
    A = layer(R); B = layer(R + 4, th); envs = set()
    for p in A[np.linalg.norm(A, axis=1) < R * 0.6]:
        d = B - p; d = d[np.linalg.norm(d, axis=1) < 1.2]                     # all B atoms within a fixed radius (no tie ambiguity)
        envs.add(tuple(sorted(tuple(np.round(v, dec) + 0.0) for v in d)))
    return len(envs)
print('(1) commensurate angles (r = 1 family) near the magic angle:')
for m in range(26, 36):
    th = np.degrees(np.arccos((3 * m * m + 3 * m + .5) / (3 * m * m + 3 * m + 1))); N = 4 * (3 * m * m + 3 * m + 1)
    print(f'   m = {m}: theta = {th:.4f} deg, {N} atoms per moire cell')
m = 2; thc = np.arccos((3 * m * m + 3 * m + .5) / (3 * m * m + 3 * m + 1))
ctrl = rooms(0.0, 10)
print(f'(2) control theta = 0: {ctrl} environments (expected 2)')
for name, th in (('commensurate m = 2 (%.3f deg, 76 atoms per cell)' % np.degrees(thc), thc), ('generic 13.0 deg', np.radians(13.0))):
    print(f'   {name}: ' + ', '.join(f'R={R}: {rooms(th, R)}' for R in (8, 14, 20)))
print('FINAL ok' if ctrl == 2 else 'FINAL FAIL (control)')
