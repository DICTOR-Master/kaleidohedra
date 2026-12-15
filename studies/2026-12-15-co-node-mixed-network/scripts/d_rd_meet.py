# DICTO 15 Dec: regular dodecahedra + RDs as cells on his CO node (14 ports: 6 axes, 8 diagonals), one bottle length.
# Step 2: one dodecahedron D and one RD sharing a node. The node is turned to D's corner (best position, flex 1.43 deg); the RD
# puts a corner (3- or 4-edged) on the node with its edges on FREE ports (not D's), each within the flex limit; then: do the
# two cells overlap (interiors), and what do they share (node only, a bottle, a face)? Numerical (1e-9). With Claude (Anthropic).
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
from scipy.spatial.transform import Rotation as Rot
import co_flex as C
FLEX = float(__import__('sys').argv[1]) if len(__import__('sys').argv) > 1 else 6.0
S = C.solids(); D = S['regular dodecahedron']; RD = S['rhombic dodecahedron']
lD = min(np.linalg.norm(D[i] - D[j]) for i, j in C.edges(D)); lR = min(np.linalg.norm(RD[i] - RD[j]) for i, j in C.edges(RD))
RD = RD * lD / lR                                          # one bottle length
ED, ER = C.edges(D), C.edges(RD)
def nb(X, E, v): return [j for e in E for j in e if v in e and j != v]
def halfspaces(X):
    h = ConvexHull(X); return h.equations                  # a.x + b <= 0 inside
def overlap(X, Y):
    """interiors overlap? LP: max t with A x + b <= -t for both"""
    H = np.vstack([halfspaces(X), halfspaces(Y)])
    A = np.hstack([H[:, :3], np.ones((len(H), 1))]); c = [0, 0, 0, -1]
    r = linprog(c, A_ub=A, b_ub=-H[:, 3], bounds=[(None, None)] * 3 + [(None, 1)])
    return r.status == 0 and -r.fun > 1e-7
def shared(X, Y):
    P = [p for p in X if min(np.linalg.norm(Y - p, axis=1)) < 1e-7]
    return len(P)
v0 = 0                                                     # D corner (1,1,1)
dD = np.array([(D[j] - D[v0]) / lD for j in nb(D, ED, v0)])
fl, used = C.corner_flex(dD)
# recover the node rotation: best assignment again, keep R
best = None
for first in (0, 6):
    for rest in itertools.permutations([i for i in range(14) if i != first], 2):
        B = C.PORTS[[first, *rest]]; U, _, Vt = np.linalg.svd(dD.T @ B); d = np.sign(np.linalg.det(Vt.T @ U.T))
        R = Vt.T @ np.diag([1, 1, d]) @ U.T
        m = np.degrees(np.arccos(np.clip(np.sum((dD @ R.T) * B, 1), -1, 1))).max()
        if best is None or m < best[0]: best = (m, (first, *rest), R)
mD, portsD, RnD = best                                     # RnD maps world directions -> node frame
print(f'D corner flex {mD:.4f} deg, D uses ports {portsD}')
free = [i for i in range(14) if i not in portsD]
found = {}
for w in range(len(RD)):
    dR = np.array([(RD[j] - RD[w]) / lD for j in nb(RD, ER, w)])
    k = len(dR)
    for ports in itertools.permutations(free, k):
        B = C.PORTS[list(ports)]
        # RD orientation Q (rotation of the RD) so that Q dR (node frame via RnD) ~ B: Kabsch of (RnD @ Q) dR -> B
        U, _, Vt = np.linalg.svd(dR.T @ B); d = np.sign(np.linalg.det(Vt.T @ U.T))
        M = Vt.T @ np.diag([1, 1, d]) @ U.T                # dR -> node frame
        m = np.degrees(np.arccos(np.clip(np.sum((dR @ M.T) * B, 1), -1, 1))).max()
        if m > FLEX: continue
        Q = RnD.T @ M                                       # world rotation of the RD
        Y = (RD - RD[w]) @ Q.T + D[v0]
        if overlap(D, Y): continue
        key = (k, tuple(sorted(ports)))
        if key in found: continue
        nsh = shared(D, Y)
        # shared bottles: both ends shared and an edge of both
        sb = sum(1 for i, j in ED if min(np.linalg.norm(Y - D[i], axis=1)) < 1e-6 and min(np.linalg.norm(Y - D[j], axis=1)) < 1e-6)
        found[key] = (round(m, 3), nsh, sb)
for key, val in sorted(found.items(), key=lambda kv: kv[1]):
    print(f'RD {key[0]}-corner on ports {key[1]}: RD flex {val[0]} deg, shared corners {val[1]}, shared bottles {val[2]}')
print('placements without overlap:', len(found), '(flex limit', FLEX, 'deg)')
