# Kinds of heptahedron in each set (21 Dec 2026; with Claude (Anthropic)): cones of the centre bodies (#126) and the corner variants,
# #126 face split. Kind = congruence class of the cone with its apex (kept corner); mirror images counted together, and chirality
# reported (a kind is chiral if its mirror image does not occur as a rotation of it).
import numpy as np, itertools
exec(open('shared_shapes.py').read().split("SOL = [")[0])
def canon(a, t, mirror=False):
    best = None
    for p in itertools.permutations(range(3)):
        x = [t[i] - a for i in p]; L = [np.dot(x[i], x[i]) for i in range(3)] + [np.dot(x[1]-x[2], x[1]-x[2]), np.dot(x[0]-x[2], x[0]-x[2]), np.dot(x[0]-x[1], x[0]-x[1])]
        vol = np.linalg.det(np.array(x)); key = tuple(np.round(L, 7)) + ((round(np.sign(vol)),) if mirror else ())
        if best is None or key < best: best = key
    return best
SOL = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']; ok = True
for nm in SOL:
    V = verts(nm); F = faces(V)
    for an, A in (('centre', np.zeros(3)), ('corner', V[0])):
        cones = [(A, t) for f in F if abs(np.dot(f[1], A - V[f[0][0]])) >= 1e-5 for t in splits(V, f)[0][1]]
        kinds = {canon(a, t) for a, t in cones}
        # a kind is "chiral in the set" if a permutation-signed version distinguishes: count classes with orientation
        okinds = {canon(a, t, True) for a, t in cones}
        print(f'{nm:13s} {an:7s} cones {len(cones):3d}  kinds (mirrors together) {len(kinds)}  with mirror images apart {len(okinds)}')
        if an == 'centre': ok &= len(kinds) == 1
print('FINAL ok' if ok else 'FINAL FAIL: #126 centre bodies should have one kind each')
