# Network-Frustruus approximants, corrected (the first search measured misfit only along two long, nearly parallel vectors, which
# hides large strain across them: spurious one-atom "supercells"). Now: for each fcc supercell M (integer 2x2, det > 0, entries |m| <= 14),
# take the nearest bcc integer supercell N = round(B^-1 F M); the true strain is the 2x2 map T = (B N)(F M)^-1; its two stretches are
# the singular values of T; the misfit is max |stretch - 1|. Report the smallest-area supercell for misfit < 4%, 2%, 1%, 0.5%.
# With Claude (Anthropic). Float. Control: identical nets (B = F) must give the one-atom cell with misfit 0.
import itertools, numpy as np
af, ab = 3.59, 2.866
F = np.array([[af / 2 ** .5, 0], [af / 2 ** .5 / 2, af / 2 ** .5 * 3 ** .5 / 2]]).T
B = np.array([[ab / 2, ab * 2 ** .5 / 2], [ab / 2, -ab * 2 ** .5 / 2]]).T
def search(F, B, R=14):
    Bi = np.linalg.inv(B); res = {}
    for a, b, c, d in itertools.product(range(-R, R + 1), repeat=4):
        M = np.array([[a, b], [c, d]]); det = a * d - b * c
        if det <= 0: continue
        N = np.round(Bi @ F @ M)
        if abs(np.linalg.det(N)) < 0.5: continue
        T = (B @ N) @ np.linalg.inv(F @ M); s = np.linalg.svd(T, compute_uv=False); mis = max(abs(s - 1))
        area = det * abs(np.linalg.det(F))
        for eps in (0.04, 0.02, 0.01, 0.005):
            if mis < eps and (eps not in res or area < res[eps][0] - 1e-9): res[eps] = (area, mis, det, abs(round(np.linalg.det(N))), s)
    return res
ctrl = search(F, F, 3); okc = 0.005 in ctrl and ctrl[0.005][2] == 1
r = search(F, B)
for eps in (0.04, 0.02, 0.01, 0.005):
    if eps in r:
        area, mis, nf, nb, s = r[eps]
        print(f'misfit < {eps:.1%}: smallest approximant patch {area:.1f} A^2 = {nf} fcc + {nb} bcc interface atoms; stretches {s[0]:.4f}, {s[1]:.4f}', flush=True)
    else: print(f'misfit < {eps:.1%}: none with entries <= 14', flush=True)
print('control (identical nets): one-atom cell, misfit 0:', okc)
print('FINAL ok' if okc else 'FINAL FAIL (control)')
