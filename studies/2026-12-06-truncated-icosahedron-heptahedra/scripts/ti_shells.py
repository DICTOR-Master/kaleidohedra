# Do the truncated icosahedron's 180 #126 heptahedra grow shells by DICTO's shell rule without overlaps? (DICTO 6 Dec 2026: "build a
# truncated icosahedron on the research branch"; shell recipes only if verified.) With Claude (Anthropic). Double precision.
# Adapted from penta_shells.py (studies/2026-12-05-penta-die-heptahedra). Shell rule (studies/2026-11-30-heptahedron-spacefiller,
# TWO SHELLS): each piece makes copies moved by (2/3)(X - centre) for its three cut corners X; duplicates removed. Per shell: new
# pieces and overlapping pairs (LP depth > 1e-7 over all near pairs). Control: the regular dodecahedron's 60 (recorded: no overlaps).
# Usage: python3 scripts/ti_shells.py [NS]   (NS shells, default 1)
import sys, numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ti_common import truncated_icosahedron, dodecahedron, tets, cut, shell_copies, depth
NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1
BAD = []
def grow(core, ns, label):
    seen = {tuple(np.round(T.ravel(), 7)) for T in core}; layer = list(core); allT = list(core)
    for s in range(1, ns + 1):
        new = shell_copies(layer, seen)
        allP = [cut(T) for T in allT + new]; cen = np.array([P.mean(0) for P in allP]); rad = max(np.ptp(P, 0).max() for P in allP)
        tree = cKDTree(cen); worst = 0.0; bad = 0; pairs = 0
        for n, i in enumerate(range(len(allT), len(allT) + len(new))):
            for j in tree.query_ball_point(cen[i], 2 * rad):
                if j == i or (j >= len(allT) and j < i): continue
                pairs += 1; dd = depth(allP[i], allP[j])
                if dd > 1e-7: bad += 1; worst = max(worst, dd)
            if n % 50 == 0: print(f'PROGRESS {n / len(new):.3f} {label} shell {s}', flush=True)
        allT += new; layer = new
        print(f'{label} shell {s}: {len(new)} new, {len(allT)} total, {pairs} near pairs, overlapping pairs {bad}, worst depth {worst:.3e}', flush=True)
        BAD.append(bad)
    return allT
grow(tets(*dodecahedron()), NS, 'CONTROL dodecahedron')
grow(tets(*truncated_icosahedron()), NS, 'Truncated icosahedron')
print('FINAL ok' if BAD and not any(BAD) else f'FINAL FAIL (overlapping pairs per shell: {BAD})')
