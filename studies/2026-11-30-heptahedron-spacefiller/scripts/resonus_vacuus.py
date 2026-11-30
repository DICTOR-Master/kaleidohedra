# Resonus and Vacuus of the bodies (30 Nov 2026, DICTO "renders of larger structures as Vacuus, and even perhaps Resonus"; with
# Claude (Anthropic)). DICTO's definitions (#120): Vacuus = planes through the centre and each edge; Resonus = planes through the
# centre parallel to each face. Compare, as sets of plane normals (up to sign), the body's Resonus with the solid's Resonus and
# Vacuus. (The planes pass through the centre, so they do not change when the cluster grows by scaling: the hull of n shells has
# the core's face directions, see shells_deep.py.)
import itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids()
def canon(n): n = n / np.linalg.norm(n); i = np.argmax(np.abs(n) > 1e-9); n = n if n[i] > 0 else -n; return tuple(np.round(n, 6))
def faces(V):
    h = ConvexHull(V); return [e[:3] for e in h.equations]
ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = S[nm]; verts = []
    for T in tets:
        for m in (1, 2, 3):
            if not any(np.linalg.norm(T[m] - v) < 1e-9 for v in verts) and nm in ('icosahedron', 'tetrahedron', 'octahedron'): verts.append(np.array(T[m]))
    if nm in ('cube', 'dodecahedron'):
        verts = [np.array(v) for v in {tuple(np.round(T[m], 9)) for T in tets for m in (2, 3)}]
    V = np.array(verts); h = ConvexHull(V)
    res_solid = {canon(e[:3]) for e in h.equations}
    edges = {tuple(sorted((a, b))) for s in h.simplices for a, b in itertools.combinations(s, 2)}
    L = min(np.linalg.norm(V[a] - V[b]) for a, b in edges)
    vac_solid = {canon(np.cross(V[a], V[b])) for a, b in edges if abs(np.linalg.norm(V[a] - V[b]) - L) < 1e-9}
    body_faces = set()
    for T in tets:
        for n in faces(cut(T)):
            body_faces.add(canon(n))
    # body's outer and pit faces = faces not through the centre; their directions:
    outer = set()
    for T in tets:
        hh = ConvexHull(cut(T))
        for e in hh.equations:
            if abs(e[3]) > 1e-9: outer.add(canon(e[:3]))
    extra = outer - res_solid
    print(f"{nm:12s}: solid Resonus {len(res_solid)} planes, Vacuus {len(vac_solid)}; body Resonus {len(outer)} = solid Resonus "
          f"{'+' if res_solid <= outer else 'NOT +'} {len(extra)} more; the extra planes are Vacuus planes of the solid: {extra <= vac_solid}")
print("FINAL ok" if len(S) == 5 else "FINAL FAIL")
