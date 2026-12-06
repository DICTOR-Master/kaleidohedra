# The flips of the truncated icosahedron's 180 #126 heptahedra (each piece's point reflection through the centre of its
# parallelepiped, O + (a1 + a2 + a3)/2, ai = (2/3)(Xi - O): the piece turned over onto its own hexagon). With Claude (Anthropic).
# Adapted from penta_flips.py (studies/2026-12-05-penta-die-heptahedra). Checks (LP depth > 1e-7 over all near pairs): flips vs body,
# flips vs flips, flips vs shell 1 (the slid copies). Control: the regular dodecahedron's 60 (recorded: body + flips, 0 overlaps).
# Negative control: the TI's flips moved by a tenth of their parallelepiped edge a1 must overlap the body.
import sys, numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ti_common import truncated_icosahedron, dodecahedron, tets, cut, flip, shell_copies, depth
def check(core, label, nudge=0.0):
    body = [cut(T) for T in core]; flips = [flip(T) - nudge * (2 / 3) * (T[1] - T[0]) for T in core]
    shell = [cut(U) for U in shell_copies(core)]
    allP = body + flips + shell; tag = ['body'] * len(body) + ['flip'] * len(flips) + ['shell1'] * len(shell)
    cen = np.array([P.mean(0) for P in allP]); rad = max(np.ptp(P, 0).max() for P in allP); tree = cKDTree(cen)
    bad = {}; worst = {}; pairs = 0
    for n, i in enumerate(range(len(body), len(body) + len(flips))):
        for j in tree.query_ball_point(cen[i], 2 * rad):
            if j == i or (len(body) <= j < i): continue
            pairs += 1; dd = depth(allP[i], allP[j])
            if dd > 1e-7: k = 'flip-' + tag[j]; bad[k] = bad.get(k, 0) + 1; worst[k] = max(worst.get(k, 0), dd)
        if n % 30 == 0: print(f'PROGRESS {n / len(flips):.3f} {label}', flush=True)
    print(f'{label}: {len(body)} body, {len(flips)} flips, {len(shell)} shell-1 copies, {pairs} near pairs; overlapping pairs {bad or 0}; worst {worst or 0}', flush=True)
    return not bad
ok1 = check(tets(*dodecahedron()), 'CONTROL dodecahedron')
ok2 = check(tets(*truncated_icosahedron()), 'Truncated icosahedron')
neg = check(tets(*truncated_icosahedron()), 'NEGATIVE CONTROL truncated icosahedron, flips moved by a1/10', nudge=0.1)
print('FINAL ok' if ok1 and ok2 and not neg else f'FINAL FAIL (control {ok1}, TI {ok2}, negative control detected overlaps: {not neg})')
