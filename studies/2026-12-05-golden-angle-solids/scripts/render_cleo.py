# Renders of the DICTO Icosahedron Heptahedron (I piece, cut from the Cleo-Icos) and its space filling (30 Nov 2026, with Claude (Anthropic)).
# The Cleo-Icos (#29): the pyramid from the centre of an icosahedron of edge 1 to one face. Scaled 3x, its three face
# corners cut at one third (parallel to the opposite faces), centre corner kept. Its tiling is the affine image of the
# exactly checked tiling of the regular case (tiling_exact.py): the affine map A sends the regular tetrahedron's corners
# (0,0,0), (3,3,0), (3,0,3), (0,3,3) to the Cleo-Icos's centre and face corners; translations and point reflections
# go to translations and point reflections, so the images tile space.
# Panels: (a) the piece H; (b) a cluster of pieces pulled apart; (c) the same cluster assembled. Geometry exactly as in
# tiling_exact.py (H and its point reflection through (2,2,2), each translated by the fcc lattice of cube side 4).
# Own z-buffer rasteriser (numpy), orthographic, 3x supersampled; outlines where the (piece, face) id changes, so every edge is
# crisp at the final size (render standard: solid faces, crisp edges, no haze). Colours: H tetrahedron red (205, 62, 40);
# its point reflection (the second orientation of the same shape) neutral slate.
# Usage: render.py OUT.png LOGO.png
import sys, itertools, numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
OUT, LOGO = sys.argv[1], sys.argv[2]
SS, W1, H1 = 3, 1000, 1000
RED, SLATE = np.array([214, 160, 60]) / 255, np.array([120, 132, 150]) / 255
T = np.array([(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)], float)
H = [T[0]] + [2 / 3 * T[c] + 1 / 3 * T[d] for c in (1, 2, 3) for d in range(4) if d != c]
H = np.array(H); HI = 4 - H
PHI = (1 + 5 ** 0.5) / 2
r_in = PHI ** 2 / (2 * 3 ** 0.5)                       # inradius of the icosahedron of edge 1
F = 3 * np.array([(0, 0, 0)] + [(np.cos(a) / 3 ** 0.5, np.sin(a) / 3 ** 0.5, r_in) for a in (0, 2 * np.pi / 3, 4 * np.pi / 3)])
Mx = np.linalg.solve(T[1:] - T[0], F[1:] - F[0]).T     # linear part: T[i] - T[0] -> F[i] - F[0]
aff = lambda V: (V - T[0]) @ Mx.T + F[0]
assert np.allclose(aff(T), F)
side = np.linalg.norm(F[1] - F[0]) / 3; base = np.linalg.norm(F[1] - F[2]) / 3
assert abs(base - 1) < 1e-12 and abs(side - np.sin(2 * np.pi / 5)) < 1e-12   # face edge 1, side = circumradius
assert abs(8 * abs(np.linalg.det(Mx)) - PHI ** 2) < 1e-12              # volume of the piece: phi^2 (regular piece: 8)
H = aff(H); HI = aff(HI)
def faces(V):
    """Faces of a convex polytope as ordered vertex index lists, coplanar hull triangles merged."""
    hull = ConvexHull(V); out = {}
    for eq, simp in zip(hull.equations, hull.simplices):
        key = tuple(np.round(eq, 6)); out.setdefault(key, set()).update(simp)
    F = []
    for key, idx in out.items():
        idx = list(idx); n = np.array(key[:3]); c = V[idx].mean(0); u = V[idx[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u)); F.append((n, idx))
    return F
FH = faces(H)
assert sorted(len(i) for _, i in FH) == [3, 3, 3, 5, 5, 5, 6]
def rot(elev, azim):
    a, e = np.radians(azim), np.radians(elev)
    Rz = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
    Rx = np.array([[1, 0, 0], [0, np.cos(e), -np.sin(e)], [0, np.sin(e), np.cos(e)]])
    return Rx @ np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]]) @ Rz
def view(d):
    """Orthographic view looking along -d (d points to the viewer), z up on screen."""
    d = np.array(d, float); d /= np.linalg.norm(d); r = np.cross([0, 0, 1], d); r /= np.linalg.norm(r); u = np.cross(d, r)
    return np.array([r, u, d])
LIGHT = np.array([-0.45, 0.55, 0.70]); LIGHT /= np.linalg.norm(LIGHT)   # in view space: upper left, toward the viewer
def render(pieces, R, lim, center, glass=None):
    """pieces: list of (vertices (n,3), colour). Returns an RGB image W1 x H1."""
    N = SS * W1; z = np.full((N, N), -np.inf); col = np.ones((N, N, 3)); ids = np.full((N, N), -1, np.int64)
    fid = 0
    for V, colr in pieces:
        Fs = faces(V); Vv = (V - center) @ R.T
        P = np.c_[(Vv[:, 0] / lim + 1) * N / 2, (1 - Vv[:, 1] / lim) * N / 2, Vv[:, 2]]
        for n, idx in Fs:
            nv = R @ n
            if nv[2] <= 0: fid += 1; continue
            shade = colr * (0.66 + 0.40 * max(0.0, nv @ LIGHT)) + 0.10 * max(0.0, nv @ LIGHT) ** 12
            for k in range(1, len(idx) - 1):
                tri = P[[idx[0], idx[k], idx[k + 1]]]
                x0, y0 = np.maximum(np.floor(tri[:, :2].min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri[:, :2].max(0)).astype(int), N - 1)
                if x1 < x0 or y1 < y0: continue
                X, Y = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
                (ax, ay, az), (bx, by, bz), (cx, cy, cz) = tri
                den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
                if abs(den) < 1e-12: continue
                l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den; l3 = 1 - l1 - l2
                m = (l1 >= -1e-9) & (l2 >= -1e-9) & (l3 >= -1e-9); Z = l1 * az + l2 * bz + l3 * cz
                zb = z[y0:y1 + 1, x0:x1 + 1]; m &= Z > zb
                zb[m] = Z[m]; col[y0:y1 + 1, x0:x1 + 1][m] = np.clip(shade, 0, 1); ids[y0:y1 + 1, x0:x1 + 1][m] = fid
            fid += 1
    if glass is not None:
        GV = (glass - center) @ R.T
        GP = np.c_[(GV[:, 0] / lim + 1) * N / 2, (1 - GV[:, 1] / lim) * N / 2, GV[:, 2]]
        gz = np.full((N, N), -np.inf); gid = np.full((N, N), -1, np.int64)
        for gf, (n, idx) in enumerate(faces(glass)):
            if (R @ n)[2] <= 0: continue
            for kk in range(1, len(idx) - 1):
                tri = GP[[idx[0], idx[kk], idx[kk + 1]]]
                x0, y0 = np.maximum(np.floor(tri[:, :2].min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri[:, :2].max(0)).astype(int), N - 1)
                X, Y = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
                (ax, ay, az), (bx, by, bz), (cx, cy, cz) = tri
                den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
                if abs(den) < 1e-12: continue
                l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den; l3 = 1 - l1 - l2
                m = (l1 >= -1e-9) & (l2 >= -1e-9) & (l3 >= -1e-9); Z = l1 * az + l2 * bz + l3 * cz
                sl = (slice(y0, y1 + 1), slice(x0, x1 + 1))
                m &= Z > gz[sl]
                gz[sl][m] = Z[m]; gid[sl][m] = gf
        front = (gid >= 0) & (gz >= z - 1e-6)
        col[front] = col[front] * 0.72 + np.array([0.62, 0.78, 0.92]) * 0.28
        ge = np.zeros((N, N), bool)
        for dy, dx in ((0, 1), (1, 0)):
            a = gid[dy:, dx:]; b = gid[:N - dy, :N - dx]; d = a != b
            ge[dy:, dx:] |= d
        for sft in range(1, SS + 1):
            ge[sft:, :] |= ge[:-sft, :]
        col[ge] = np.array([0.45, 0.50, 0.58])
    edge = np.zeros((N, N), bool)
    for dy, dx in ((0, 1), (1, 0), (1, 1), (1, -1)):
        a = ids[max(dy, 0):N, max(dx, 0):N + min(dx, 0)]; b = ids[0:N - dy, max(-dx, 0):N - max(dx, 0)]
        d = a != b
        edge[max(dy, 0):N, max(dx, 0):N + min(dx, 0)] |= d; edge[0:N - dy, max(-dx, 0):N - max(dx, 0)] |= d
    # thicken to about 2 px at final size
    e2 = edge.copy()
    for s in range(1, SS + 1):
        e2[s:, :] |= edge[:-s, :]; e2[:, s:] |= edge[:, :-s]
    col[e2] = np.array([0.13, 0.12, 0.12])
    img = Image.fromarray((col * 255).astype(np.uint8)).resize((W1, H1), Image.LANCZOS)
    return img
fcc = [np.array(t) for t in itertools.product(range(-8, 9, 2), repeat=3) if sum(t) % 4 == 0]
RED = np.array([58, 112, 205]) / 255   # 1 Dec: the I piece in the icosahedron blue (this script's own figure only)
C0 = aff(np.array([[2.0, 2.0, 2.0]]))[0]
cluster = []
H0 = np.array([T[0]] + [2 / 3 * T[c] + 1 / 3 * T[d] for c in (1, 2, 3) for d in range(4) if d != c]); HI0 = 4 - H0
for S0, colr in ((H0, RED), (HI0, SLATE)):
    for t in fcc:
        V = aff(S0 + t); c = V.mean(0)
        if np.linalg.norm(c - C0) <= 3.7 * np.linalg.norm(F[1] - F[0]) / (3 * 2 ** 0.5): cluster.append((V, colr, c))
# (a): the hexagon, one pentagon and two triangles face the viewer (their normals have positive dot with the view direction)
RA = view((1.0, -0.2, 0.15)); RA = view(RA[2] + 0.35 * RA[1])
pa = render([(H, RED)], RA, 3.6, aff(T).mean(0), glass=aff(T))
R = view((1.0, -0.42, 0.5))
apart = [(V + 0.95 * (c - C0), colr) for V, colr, c in cluster]
lim = max(np.abs(((np.vstack([V for V, _ in apart]) - C0) @ R.T)[:, :2]).max(), 1) * 1.04
pb = render(apart, R, lim, C0)
limc = np.abs(((np.vstack([V for V, _, _ in cluster]) - C0) @ R.T)[:, :2]).max() * 1.05
pc = render([(V, colr) for V, colr, _ in cluster], R, limc, C0)
W, Hh = 3 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((pa, '(a) the piece in its Cleo-Icos', '3 triangles, 3 pentagons, 1 hexagon; volume φ²'),
                                   (pb, '(b) pulled apart', f'{len(cluster)} pieces, two orientations'),
                                   (pc, '(c) assembled', 'no gaps, no overlaps (exact)'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The Cleo-Icos with three corners cut fills space', fill=(30, 30, 30), font=fb)
try:
    logo = Image.open(LOGO).convert('RGBA'); logo.thumbnail((150, 60)); canvas.paste(logo, (W - logo.width - 30, Hh - logo.height - 20), logo)
except Exception:
    d.text((W - 300, Hh - 50), 'DICTO · dictospheres.com', fill=(110, 100, 90), font=fr)
canvas.save(OUT)
print(len(cluster), 'pieces; FINAL ok' if len(cluster) > 8 else 'FINAL FAIL (cluster too small)')
