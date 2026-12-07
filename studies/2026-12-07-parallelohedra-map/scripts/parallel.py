# Is the golden shear a copy of the Bain picture? (DICTO 7 Dec 2026, "yes run a check"). With Claude (Anthropic). Float.
# (1) Selling parameters along the Bain line (bct, primitive basis, Euclidean metric): c/a < sqrt2 (TO), = sqrt2 (fcc RD), > sqrt2 (ED),
#     to see the pattern of the Bain EDs. (2) The fifth zone of the skewed EDs in terms of the skewed RD's four directions, against the
#     Bain ED's fifth zone (the 4-fold axis) in terms of the RD's four: is E16 the golden counterpart of the elongation axis?
import itertools, numpy as np
exec(open('place.py').read().split("TYPE = {")[0])
def bct_basis(r):
    a = 1.0; c = r * a; return np.array([[a, 0, 0], [0, a, 0], [a / 2, a / 2, c / 2]]).T
print('(1) Bain line, Selling parameters (normalised, sorted):')
for r in (1.0, 1.2, 2 ** .5, 1.6, 2.0, 2.5):
    s = selling(bct_basis(r), np.eye(3)); z = int(np.sum(np.abs(s) < 1e-6))
    print(f'   c/a = {r:.4f}: {sorted(np.round(s, 4).tolist())} ({z} zeros)')
print('   skewed RD (DICTO FCC):', sorted([1.0, 1.0, 0.0, 0.0, 0.618, 0.618]), '| skewed ED #16:', sorted([0.0, 1.0, 1.0, 0.618, 0.618, 0.618]))
RDg = [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]
cz = np.linalg.lstsq(np.array(RDg[:3]).T, np.array([0, 0, 1.]), rcond=None)[0]
print('(2) Bain ED fifth zone (z axis) in terms of the RD directions g1..g3:', np.round(cz, 6), ' (z = (g1 - g2 - g3 + g4) x sqrt3/4)')
for name, E in (('E16', E16), ('E18', E18)):
    ce = np.linalg.solve(np.array(D4[:3]).T, E); print(f'    {name} in terms of the skewed RD directions g1..g3: {np.round(ce, 6)}; angles to g1..g4 (deg):',
          [round(np.degrees(np.arccos(abs(E @ g))), 3) for g in D4])
print('    z-axis angles to the RD directions (deg):', [round(np.degrees(np.arccos(abs(np.array([0, 0, 1.]) @ g))), 3) for g in RDg])
print('FINAL ok' if len(D4) == 4 else 'FINAL FAIL')
