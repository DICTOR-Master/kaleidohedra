# Do the C60-proportioned pentakis dodecahedron's 60 #126 heptahedra grow a first shell by DICTO's shell rule without overlaps? (DICTO 6 Dec 2026:
# the first of the Fullerene heptahedra; shell recipes only if verified.) With Claude (Anthropic). Double precision.
# Adapted from pdh_shells.py (studies/2026-12-06-pentagonal-hexecontahedron-heptahedra). Shell rule (studies/2026-11-30-heptahedron-spacefiller,
# TWO SHELLS): each piece makes copies moved by (2/3)(X - centre) for its three cut corners X; duplicates removed. Per shell: new
# pieces and overlapping pairs (LP depth > 1e-7 over all near pairs). Control: the regular dodecahedron's 60 (recorded: no overlaps).
# Usage: python3 scripts/c60_shells.py [NS]   (NS shells, default 1)
import sys, numpy as np
from scipy.spatial import cKDTree
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from c60_common import tets_pk, tets_dodecahedron, cut, shell_copies, depth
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
grow(tets_dodecahedron(), NS, 'CONTROL dodecahedron')
grow(tets_pk(), NS, 'C60-proportioned pentakis dodecahedron')
print('FINAL ok' if BAD and not any(BAD) else f'FINAL FAIL (overlapping pairs per shell: {BAD})')
