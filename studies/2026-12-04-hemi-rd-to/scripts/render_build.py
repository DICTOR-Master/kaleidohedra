# Renders of DICTO's Hemi RD build from the EXACT coordinates (data/exact_build.json, written by exact_hemi_build.py).
# Renderer: the house numpy z-buffer rasteriser of studies/2026-12-02-hepta-axis-rule/renders/render_cleo.py (copied unchanged:
# orthographic, 3x supersampled, solid faces, outlines where the face id changes; render standard: solid faces, crisp edges, no haze).
# Colours (neutral; no app solid colour is implied): central rhombic dodecahedron slate; the 12 halves sand; cube pyramids sage.
# Usage: render_build.py STUDYDIR
import sys, json, numpy as np
from fractions import Fraction as Fr
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
ROOT = sys.argv[1]; LOGO = f'{ROOT}/figures/dicto-logo.png'
SS, W1, H1 = 3, 1000, 1000
def faces(V):
    hull = ConvexHull(V); out = {}
    for eq, simp in zip(hull.equations, hull.simplices):
        key = tuple(np.round(eq, 6)); out.setdefault(key, set()).update(simp)
    F = []
    for key, idx in out.items():
        idx = list(idx); n = np.array(key[:3]); c = V[idx].mean(0); u = V[idx[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u)); F.append((n, idx))
    return F
def view(d):
    d = np.array(d, float); d /= np.linalg.norm(d); r = np.cross([0, 0, 1], d); r /= np.linalg.norm(r); u = np.cross(d, r)
    return np.array([r, u, d])
LIGHT = np.array([-0.45, 0.55, 0.70]); LIGHT /= np.linalg.norm(LIGHT)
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
D = json.load(open(f'{ROOT}/data/exact_build.json'))
arr = lambda vs: np.array([[float(Fr(x)) for x in v] for v in vs])
SLATE, SAND, SAGE, STONE = (np.array(c) / 255 for c in ((122, 134, 152), (222, 196, 150), (132, 168, 140), (200, 200, 196)))
central = [(arr(p['vertices']), SLATE) for k, p in D['pieces'].items() if p['role'].startswith('central')]
halves = [(arr(p['vertices']), SAND) for k, p in D['pieces'].items() if not p['role'].startswith('central')]
pyrs = [(arr(v), SAGE) for v in D['pyramids']]
Z = arr(D['Z'])
R = view((1.0, 0.62, 0.48)); lim = 2.35; C = np.zeros(3)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
def sheet(panels, title, out):
    W, Hh = len(panels) * W1, H1 + 210
    canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
    for k, (im, t1, t2) in enumerate(panels):
        canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
    d.text((40, 12), title, fill=(30, 30, 30), font=fb)
    logo = Image.open(LOGO).convert('RGBA'); logo.thumbnail((150, 60)); canvas.paste(logo, (W - logo.width - 30, Hh - logo.height - 20), logo)
    canvas.save(out); print('wrote', out)
# Figure 1: the build, assembled and pulled apart (each half moved out along its own rhombus normal)
apart = central + [(V + 0.9 * V.mean(0) / np.linalg.norm(V.mean(0)), c) for V, c in halves]
pa = render(central + halves, R, lim, C)
pb = render(apart, R, lim * 1.45, C)
sheet([(pa, '(a) DICTO\'s build', 'one RD (two halves) + 12 halves on its 12 rhombi'),
       (pb, '(b) pulled apart', 'each half glued by its whole rhombus, cut face outward')],
      'Half rhombic dodecahedra round a rhombic dodecahedron', f'{ROOT}/figures/fig1-build.png')
# Figure 2: the six dents filled by cube pyramids give the hull Z (6 squares, 12 hexagons)
pc = render(central + halves + pyrs, R, lim, C)
pd = render([(Z, STONE)], R, lim, C)
sheet([(pc, '(a) six cube pyramids fill the dents', '14 halves + 6 pyramids = 15 (exact)'),
       (pd, '(b) the closed solid', '6 squares, 12 hexagons with long sides opposite')],
      'The dents are cube pyramids; the closed solid is a chamfered cube', f'{ROOT}/figures/fig2-closed.png')
# Figure 3: the cube's six pyramids (positive control) and the tiling unit: Z + one cube (= an RD with the 6 dents round it)
cube = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
cp = [(np.vstack([ax, cube[cube @ ax > 0]]), SAGE) for ax in np.vstack([np.eye(3), -np.eye(3)])]
pe = render([(cube, SLATE)] + [(V + 0.55 * V[0], c) for V, c in cp], R, 2.0, C)
pf = render([(cube, SLATE)] + cp, R, 1.4, C)
sheet([(pe, '(a) a cube and its six pyramids', 'apex at the centre of the next cube'),
       (pf, '(b) Kepler\'s rhombic dodecahedron', 'cube + 6 pyramids (control, exact)')],
      'Control: the cube\'s pyramids build the rhombic dodecahedron', f'{ROOT}/figures/fig3-control-rd.png')
import os
outs = [f'{ROOT}/figures/{n}.png' for n in ('fig1-build', 'fig2-closed', 'fig3-control-rd')]
print('FINAL ok' if all(os.path.getsize(o) > 50000 for o in outs) else 'FINAL FAIL (a sheet is missing or empty)')
