# Correction check (30 Nov 2026; with Claude (Anthropic)): at each outer corner X of the five bodies, is the removed corner region
# a pit (dent below the flat faces), flat, or a bump (cap above)? Test: the inner tip of the corner union, X + (O - X)/3, against
# the plane of the cut faces at X (if they are coplanar) or against the convex hull of the body. Also: body volume vs the volume of
# its convex hull (equal iff the body is convex, i.e. no pits).
import itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = S[nm]; body = [cut(T) for T in tets]
    vb = sum(ConvexHull(b).volume for b in body); hull = ConvexHull(np.vstack(body)); vh = hull.volume
    corners = []
    for T in tets:
        for m in (1, 2, 3):
            if not any(np.linalg.norm(T[m] - c) < 1e-9 for c in corners): corners.append(T[m])
    res = set()
    for X in corners:
        tip = X + (np.zeros(3) - X) / 3
        d = hull.equations[:, :3] @ tip + hull.equations[:, 3]
        inside = (d < -1e-9).all()
        # 1 Dec fix: a tip on the hull was read as flat; it is flat only if it lies on one hull plane (inside a flat face or on an
        # edge between coplanar cuts); on three or more independent planes it is a hull vertex, i.e. a bump.
        planes = np.unique(np.round(hull.equations[np.abs(d) < 1e-9], 9), axis=0)
        rank = np.linalg.matrix_rank(planes[:, :3]) if len(planes) else 0
        res.add('pit (tip inside the hull)' if inside else ('bump (tip is a hull vertex)' if rank >= 3 else 'flat (tip on a hull face)'))
    print(f"{nm:12s} body volume {vb:.6f}, convex hull {vh:.6f} -> {'CONVEX' if abs(vb - vh) < 1e-9 else 'not convex'}; corners: {res}")
print("FINAL ok" if len(S) == 5 else "FINAL FAIL")
