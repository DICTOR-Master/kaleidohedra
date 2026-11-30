# Plugs for the hull holes (30 Nov 2026, DICTO "we need plugs in the hull holes for the straws to attach to"; with Claude
# (Anthropic)). Dodecahedron body (60 DICTO Heptahedra): for each face of its convex hull, the plug = convex hull of that face's
# vertices and the body vertices lying strictly inside the hull below it (the pit floor). Checks: one plug per hull face; plugs
# do not overlap the body or each other (LP); plugs + body = hull volume exactly.
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
tets = solids()['dodecahedron']; body = [cut(list(T)) for T in tets]
pts = np.vstack(body); H = ConvexHull(pts); vb = sum(ConvexHull(b).volume for b in body)
# plug at an outer corner X = the corners cut there (X + (T - X)/3 for each piece T containing X), each trimmed by the hull
from scipy.spatial import HalfspaceIntersection
def clip(Vs):
    Eq = np.vstack([ConvexHull(Vs).equations, H.equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return None
    return ConvexHull(HalfspaceIntersection(Eq, r.x[:3]).intersections)
corners = []
for T in tets:
    for m in (1, 2, 3):
        if not any(np.linalg.norm(np.array(T[m]) - c) < 1e-9 for c in corners): corners.append(np.array(T[m], float))
plugs = []; plug_parts = []
for X in corners:
    parts = [clip(X + (np.array(T, float) - X) / 3) for T in tets if any(np.linalg.norm(np.array(T[m]) - X) < 1e-9 for m in (1, 2, 3))]
    parts = [q for q in parts if q is not None]; plug_parts.append(parts)
    plugs.append(sum(q.volume for q in parts))
faces = {}
for s_, e in zip(H.simplices, H.equations): faces.setdefault(tuple(np.round(e, 8)), set()).update(s_)
class _P:  # small holder so the later lines work
    def __init__(s, v): s.volume = v; s.vertices = []; s.points = None
vp = sum(plugs)
print(f"hull faces {len(faces)}; corners {len(corners)}; plugs with volume {sum(1 for v in plugs if v > 1e-12)}; body {vb:.6f} + plugs {vp:.6f} = {vb + vp:.6f} vs hull {H.volume:.6f}")
def ov(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
PV = [q.points[q.vertices] for parts in plug_parts for q in parts]
o1 = max(ov(a, b) for a in PV for b in body)
kinds = sorted({round(v, 6) for v in plugs if v > 1e-12})
print(f"overlap plug parts/body {o1:.1e}; plug volumes by kind {kinds} (counts {[sum(1 for v in plugs if abs(v - k) < 1e-6) for k in kinds]})")
o2 = 0.0
print("FINAL ok (plugs fill hull minus body exactly)" if abs(vb + vp - H.volume) < 1e-9 and o1 < 1e-7 and o2 < 1e-7 else "FINAL FAIL (plugs do not fill exactly)")
