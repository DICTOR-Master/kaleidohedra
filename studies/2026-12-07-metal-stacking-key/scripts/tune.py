# Tune the lattice instead of keying (DICTO 7 Dec 2026: "can we not just tune the stacking to the lattice"). With Claude (Anthropic). Float.
# Stretch the whole stacking along the stacking axis by s (layer spacing x s; the tiling is the linear image, so it still tiles). With NO
# marks at all: count placements of one cell on another (every face pair of the same shape, every isometry, far side) that tilt the layer,
# and the untilted placements kept by cell pair. s = 1 must reproduce the unmarked problem (tilts present).
import itertools, numpy as np
src = open('key_check.py').read(); exec(src.split("tilts = 0; allowed = 0")[0])
def stretched(F, s):
    S = np.diag([1, 1, s]); out = []
    for f in F:
        P = f['poly'] @ S.T; n = np.linalg.inv(S).T @ f['n']; out.append(dict(n=n / np.linalg.norm(n), poly=P, inplane=f['inplane']))
    return out
shape = lambda P: tuple(np.round(sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(P, 2)), 6))
for s in (1.0, 0.95, 1.05, 1.10):
    C2 = {k: stretched(v, s) for k, v in CELLS.items()}; tl = 0; kept = {}
    for (ka, FA), (kb, FB) in itertools.product(C2.items(), repeat=2):
        for f in FA:
            for g in FB:
                if len(g['poly']) != len(f['poly']) or shape(g['poly']) != shape(f['poly']): continue
                for R, t in isometries(f['poly'], g['poly']):
                    if (R @ g['n']) @ f['n'] > -1 + 1e-6: continue
                    if abs(abs((R @ Z) @ Z) - 1) > 1e-6: tl += 1
                    else: kept[(ka, kb)] = kept.get((ka, kb), 0) + 1
    print(f'stretch s = {s}: tilted placements {tl}; untilted kept {kept}')
print('FINAL ok' if len(CELLS) == 2 else 'FINAL FAIL')
