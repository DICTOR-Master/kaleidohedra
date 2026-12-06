# Render of the C60-proportioned pentakis dodecahedron's 60 #126 heptahedra beside the C60 cage they carry (6 Dec 2026, with Claude
# (Anthropic)). Exact geometry from c60_common.py (dodecahedron edge 1, apex t = (3 - phi) 139/145 times the face centres; the double
# values of the exact corners). (a) the 60 pieces assembled (the body), neutral tones, hexagon faces (on the surface) lighter;
# (b) the cage, same view and scale: one atom per piece at the centre of its hexagon face (small spheres), one bond per face contact
# (rods): the 60 6-5 bonds (two pieces of one dodecahedron face) and the 30 6-6 bonds (across a dodecahedron edge) in two tones.
# Rasteriser, view and shading from studies/2026-12-04-torus-sat-batch/scripts/render_cleo.py (own z-buffer, orthographic, 3x
# supersampled, outlines where the face id changes; spheres and rods drawn without facet outlines).
# Usage: render_c60.py OUT.png LOGO.png
import sys, itertools, numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from c60_common import tets_pk, cut
OUT, LOGO = sys.argv[1], sys.argv[2]
SS, W1, H1 = 3, 1100, 1100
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
    for piece in pieces:
        V, colr = piece[0], piece[1]; smooth = len(piece) > 2 and piece[2]
        Fs = faces(V); Vv = (V - center) @ R.T; pid0 = fid
        P = np.c_[(Vv[:, 0] / lim + 1) * N / 2, (1 - Vv[:, 1] / lim) * N / 2, Vv[:, 2]]
        for n, idx in Fs:
            nv = R @ n
            if nv[2] <= 0: fid += 1; continue
            cf = colr(n, idx) if callable(colr) else colr
            shade = cf * (0.66 + 0.40 * max(0.0, nv @ LIGHT)) + 0.10 * max(0.0, nv @ LIGHT) ** 12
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
                zb[m] = Z[m]; col[y0:y1 + 1, x0:x1 + 1][m] = np.clip(shade, 0, 1); ids[y0:y1 + 1, x0:x1 + 1][m] = pid0 if smooth else fid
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
TT = tets_pk(); H7 = [cut(T) for T in TT]
atoms = np.array([T[1:].mean(0) for T in TT])                  # hexagon centre = centroid of the outer triangle (A, a, b)
# bonds: pieces of one face sharing one dodecahedron corner (6-5); pieces of two faces sharing an edge (6-6)
def shared(i, j): return sum(min(np.linalg.norm(TT[j][2:] - p, axis=1)) < 1e-9 for p in TT[i][2:])
face = [k // 5 for k in range(60)]
b65 = [(i, j) for i in range(60) for j in range(i) if face[i] == face[j] and shared(i, j) == 1]
b66 = [(i, j) for i in range(60) for j in range(i) if face[i] != face[j] and shared(i, j) == 2]
L65 = {round(float(np.linalg.norm(atoms[i] - atoms[j])), 10) for i, j in b65}; L66 = {round(float(np.linalg.norm(atoms[i] - atoms[j])), 10) for i, j in b66}
assert len(b65) == 60 and len(b66) == 30 and len(L65) == 1 and len(L66) == 1, (len(b65), len(b66), L65, L66)
ratio = L65.pop() / L66.pop()
assert abs(ratio - 145 / 139) < 1e-9, ratio
def sphere(c, r, n=3):
    t = (1 + 5 ** .5) / 2
    V = np.array([(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)], float)
    V /= np.linalg.norm(V[0])
    for _ in range(n):
        h = ConvexHull(V); M = [(V[a] + V[b]) / 2 for s in h.simplices for a, b in ((s[0], s[1]), (s[1], s[2]), (s[2], s[0]))]
        V = np.unique(np.round(np.vstack([V] + [m / np.linalg.norm(m) for m in M]), 12), axis=0)
    return c + r * V
def rod(p, q, r, n=20):
    d = q - p; d /= np.linalg.norm(d); u = np.cross(d, [0.3, 0.5, 0.8]); u /= np.linalg.norm(u); w = np.cross(d, u)
    ring = [r * (np.cos(a) * u + np.sin(a) * w) for a in np.linspace(0, 2 * np.pi, n, endpoint=False)]
    return np.array([p + x for x in ring] + [q + x for x in ring])
PIECE, HEXC = np.array([0.72, 0.70, 0.66]), np.array([0.84, 0.83, 0.80])
def piece_colour(n, idx): return HEXC if len(idx) == 6 else PIECE
ATOM, C65, C66 = np.array([0.30, 0.30, 0.32]), np.array([0.64, 0.52, 0.42]), np.array([0.46, 0.55, 0.64])
L = float(np.linalg.norm(atoms[b66[0][0]] - atoms[b66[0][1]]))
cage = [(sphere(a, 0.13 * L), ATOM, True) for a in atoms]
cage += [(rod(atoms[i], atoms[j], 0.055 * L), C65, True) for i, j in b65] + [(rod(atoms[i], atoms[j], 0.055 * L), C66, True) for i, j in b66]
R = view((0.35, -1.0, 0.42))
lim = np.abs((np.vstack(H7) @ R.T)[:, :2]).max() * 1.06
pa = render([(P, piece_colour) for P in H7], R, lim, np.zeros(3))
pb = render(cage, R, lim, np.zeros(3))
W, Hh = 2 * W1, H1 + 230
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((pa, '(a) the 60 heptahedra, assembled', 'pentakis dodecahedron, apex a = 1.324781 × inradius'),
                                   (pb, '(b) the C60 cage they carry', f'one atom per piece (hexagon centre), one bond per contact'))):
    canvas.paste(im, (k * W1, 70)); d.text((k * W1 + 40, H1 + 80), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, H1 + 128), t2, fill=(90, 90, 90), font=fr)
d.text((40, 14), 'C60 (proportions) - Pentakis heptahedron', fill=(30, 30, 30), font=fb)
d.text((k * W1 + 40, H1 + 170), f'6-5 bonds (60) warm, 6-6 (30) cool; ratio {ratio:.4f} = 1.45 / 1.39', fill=(90, 90, 90), font=fr)
try:
    logo = Image.open(LOGO).convert('RGBA'); logo.thumbnail((170, 70)); canvas.paste(logo, (W - logo.width - 30, Hh - logo.height - 20), logo)
except Exception:
    d.text((W - 300, Hh - 50), 'DICTO · dictospheres.com', fill=(110, 100, 90), font=fr)
canvas.save(OUT)
print(f'60 pieces, {len(b65)} 6-5 bonds, {len(b66)} 6-6 bonds, ratio {ratio:.12f}; FINAL ok')
