# Cells for the gap pilot (DICTO 8 Dec 2026: "run a pilot of sectors to get all the necessary results"). With Claude (Anthropic). Float.
# Writes data/<name>.json ({"die": {"vertices", "faces"}}) for: the five Fedorov lattice cells (generic samples, as census.py), the two ice
# cells and the two EKP fair dice (copied from their studies).
import json, shutil, numpy as np
import os; _here = os.getcwd(); os.chdir('../../2026-12-07-parallelohedra-map/scripts'); src = open('census.py').read(); exec(src.split('res = {}')[0]); os.chdir(_here)
cases = {'fedorov_TO_triclinic': (conv(a, b, c, 77.3, 84.1, 69.7), 'P'), 'fedorov_ED_tetragonalI': (conv(a, a, 2.0, 90, 90, 90), 'I'),
         'fedorov_RD_fcc': (np.eye(3), 'F'), 'fedorov_hexprism_hexagonalP': (conv(a, a, c, 90, 90, 120), 'P'), 'fedorov_box_orthoP': (conv(a, b, c, 90, 90, 90), 'P')}
TY = {6: 'box', 8: 'hexagonal prism', 12: 'RD/ED', 14: 'TO'}; ok = True
for nm, (A, cen) in cases.items():
    B = A @ C[cen][0]; B = B / np.cbrt(abs(np.linalg.det(B))); F = [f for _, f in lattice_cell(B)]
    V = np.unique(np.round(np.vstack(F), 9), axis=0); faces = [[int(np.argmin(np.linalg.norm(V - p, axis=1))) for p in f] for f in F]
    json.dump({'die': {'vertices': V.tolist(), 'faces': faces}}, open(f'../data/{nm}.json', 'w')); print(nm, len(F), 'faces', TY.get(len(F)))
    ok &= len(F) in TY
for s, d in (('2026-12-07-ice-heptahedra', ['diamond', 'lonsdaleite']), ('2026-12-07-ekp-fair-die', ['d18_dodecahedron_cube', 'd20_dodecahedron_octahedron'])):
    for n in d: shutil.copy(f'../../{s}/data/{n}.json', f'../data/{n}.json')
print('FINAL ok' if ok else 'FINAL FAIL')
