# Puckered bond faces as keys (DICTO 7 Dec 2026: "could we change the hexagon shape?" -> chair pucker on staggered bonds, boat on
# eclipsed). With Claude (Anthropic). Float. STEP 1 (label level): each bond hexagon gets the label of its bond's conformation
# (staggered = chair, eclipsed = boat), measured from the two atoms' other bonds projected on the plane across the bond. Then the
# face-level contact test of ice_selfkey.py is repeated with face shape + label. (A shared puckered surface keeps the tiling exact
# automatically: what one cell gains the other loses.) The pucker's turning phase is not yet used (step 2, corner level).
import itertools, random, numpy as np
src = open('ice_selfkey.py').read(); exec(src.split('obs = set()')[0])
def conformation(j1, j2):
    b = P[j2] - P[j1]; b /= np.linalg.norm(b)
    def others(j, excl):
        d = np.linalg.norm(P - P[j], axis=1); nb = [t for t in np.argsort(d)[1:5] if t != excl][:3]
        v = [P[t] - P[j] for t in nb]; v = [x - (x @ b) * b for x in v]; return [x / np.linalg.norm(x) for x in v]
    A, B = others(j1, j2), others(j2, j1)
    m = min(np.degrees(np.arccos(np.clip(x @ y, -1, 1))) for x in A for y in B)
    return 'boat' if m < 10 else ('chair' if abs(m - 60) < 10 else f'other{round(m)}')
obs = set(); catalogue = {}; conf_count = {}
for i in range(6, 34):
    for k in (0, 1):
        j = idx[(i, k, 0, 0)]; A = ctype(i, k)
        for nb, shape in faces_with_neighbours(j):
            li, lk, m, n = lab[nb]
            if not (3 <= li <= 36): continue
            lab_ = shape
            if len(shape) == 15 and abs(np.linalg.norm(P[nb] - P[j]) - 3 * c / 8) < 1e-6:          # a bond hexagon
                cf = conformation(j, nb); conf_count[cf] = conf_count.get(cf, 0) + 1; lab_ = (shape, cf)
            B = ctype(li, lk); obs.add(tuple(sorted([(A, lab_), (B, lab_)]))); catalogue.setdefault(lab_, set()).add(A)
allowed = set()
for s, types in catalogue.items():
    for A, B in itertools.combinations_with_replacement(sorted(types), 2): allowed.add(tuple(sorted([(A, s), (B, s)])))
extra = allowed - obs
print('bond conformations seen:', conf_count)
print(f'face labels: {len(catalogue)}; observed contacts: {len(obs)}; allowed by shape + pucker label: {len(allowed)}; ILLEGAL but allowed: {len(extra)}')
for (a, s), (b, _) in sorted(extra, key=str): print(f'   still allowed but never seen: {a} | {b} on', ('a ' + s[1] + ' hexagon') if isinstance(s, tuple) else f'a face with {len(s)} distances')
for s, types in catalogue.items():
    if isinstance(s, tuple): print(f'   {s[1]} hexagon occurs on cells {sorted(types)}')
print('FINAL ok' if obs and set(conf_count) <= {'chair', 'boat'} else 'FINAL FAIL (unexpected conformation)')
