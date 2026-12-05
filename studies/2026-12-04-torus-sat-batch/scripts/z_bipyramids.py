# Face bipyramids of the TRD (hcp Voronoi cell), 5 Dec 2026 (DICTO "1 ok": face-bipyramid screen; with Claude (Anthropic)).
# For a face of the Voronoi cell of the site at the origin, the bipyramid joins the face to the two sites it separates: the origin and
# its reflection in the face plane (the neighbouring hcp site). This is the volumetric "diamond" of Hermeline 2009 (as stated by
# Bunge, Botsch, Alexa 2021, section 6.2). Output in the format of z_glue.json (classes with 'pieces' in true coordinates, first piece
# centred as in z_glue.py) so that run_shapes.py can test each bipyramid alone. Exact check: the reflected apex is an integer TRDP point.
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
spec = kinds.trdp()
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4]); Ai = np.linalg.inv(A)
Zi = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == 'Z'); c0 = (Zi @ A.T).mean(0)
out = []; ok = True
for lab, name in (('R', 'trd_rhombus_bipyramid'), ('Z', 'trd_trapezoid_bipyramid_control')):
    P = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == lab) @ A.T   # apex at the origin
    B = P[1:]; n = np.cross(B[1] - B[0], B[2] - B[0]); n /= np.linalg.norm(n); apex2 = 2 * (B[0] @ n) * n
    a2 = apex2 @ Ai.T; ok = ok and bool(np.allclose(a2, np.round(a2), atol=1e-9))                    # the neighbouring site must be on the grid
    Q = np.vstack([apex2, B])
    out.append({'name': name, 'n': 2, 'faces': [3] * 8, 'pieces': [(P - c0).tolist(), (Q - c0).tolist()]})
    print(name, 'second apex (TRDP):', np.round(a2).astype(int).tolist())
json.dump({'note': 'TRD face bipyramids (Hermeline diamonds)', 'classes': out}, open(sys.argv[1], 'w'), indent=1)
print('FINAL ok' if ok and len(out) == 2 else 'FINAL FAIL (second apex off the grid)')
