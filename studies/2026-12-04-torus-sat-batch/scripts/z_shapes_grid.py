# Are plan B's shapes on the hcp grid? Map each piece of each shape back to integer TRDP coordinates (with Claude (Anthropic)).
# Pieces in z_glue.json are in true coordinates with the first copy of Z centred at the origin; undo that shift and the map A.
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
spec = kinds.trdp()
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
Zi = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == 'Z')
c0 = (Zi @ A.T).mean(0); Ai = np.linalg.inv(A)
d = json.load(open(sys.argv[1]))
for k, cl in enumerate(d['classes']):
    pcs = [(np.array(V) + c0) @ Ai.T for V in cl['pieces']]
    err = max(np.abs(P - np.round(P)).max() for P in pcs)
    print(f"shape {k}: {cl['n']} copies, {len(cl['faces'])} faces: max distance from the integer grid {err:.2e}",
          '-> ON GRID' if err < 1e-6 else '-> off grid')
    if err < 1e-6: print('   pieces (integer TRDP coords):', [np.round(P).astype(int).tolist() for P in pcs])
