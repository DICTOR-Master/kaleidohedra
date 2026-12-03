# Step 1b: test the guess that the solid is the three bipyramid pieces round one apex N, left in place (exact, sympy),
# against the numeric solid (sorted distance multisets of the 30 piece corners must agree).
import json, sys, numpy as np, sympy as sp
exec(open(sys.argv[3]).read().split('CAN = piece')[0])          # A, N, O, piece() from exact_coords.py
d = json.load(open(sys.argv[1])); NUM = np.vstack([np.array(p['v'], float) for p in d['pieces']])
PIECES = [piece(O, [A[i], A[(i + 1) % 3], N]) for i in range(3)]
EX = [p for P in PIECES for p in P]
exN = np.array([[float(c) for c in p] for p in EX])
def prof(P): D = np.linalg.norm(P[:, None] - P[None], axis=2); return np.sort(D[np.triu_indices(len(P), 1)])
print('guess (three pieces round apex N, in place): max distance-profile gap', np.abs(prof(exN) - prof(NUM)).max())
