"""Triangle renderer for this study (6 Dec 2026). With Claude (Anthropic).
The view, light and shading of the study 2026-12-04-torus-sat-batch (render_cleo.py, loaded up to its scene code as the
other studies do), extended to explicit triangles carrying a group id (outlines are drawn where the group changes, so a
face cut into triangles, or a curved strip, shows only its true edges) and to highlighted segments and dots drawn on top
with a depth test. Own z-buffer, orthographic, 3x supersampled; solid faces, crisp edges.
"""
import sys, numpy as np
from PIL import Image
_src = open(sys.argv[-1]).read(); _src = _src[:_src.index('fcc = ')]
_argv = sys.argv; sys.argv = [_argv[0], '/dev/null', '/dev/null']; exec(_src); sys.argv = _argv
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)


def rtris(tris, R, lim, center, size=1000, segs=(), dots=(), cull=True):
    """tris: list of (a, b, c, colour (rgb 0..1), group id); counter-clockwise from outside when cull=True.
    segs: list of (p, q, colour, width px); dots: list of (p, colour, radius px). Returns an RGB image size x size."""
    N = SS * size; z = np.full((N, N), -np.inf); col = np.ones((N, N, 3)); ids = np.full((N, N), -1, np.int64)
    proj = lambda X: np.c_[((X - center) @ R.T)[:, 0] / lim * N / 2 + N / 2, N / 2 - ((X - center) @ R.T)[:, 1] / lim * N / 2, ((X - center) @ R.T)[:, 2]]
    for a, b, c, colr, gid in tris:
        nrm = np.cross(b - a, c - a); L = np.linalg.norm(nrm)
        if L < 1e-15: continue
        nv = R @ (nrm / L)
        if cull and nv[2] <= 0: continue
        if nv[2] < 0: nv = -nv
        shade = np.asarray(colr) * (0.66 + 0.40 * max(0.0, nv @ LIGHT)) + 0.10 * max(0.0, nv @ LIGHT) ** 12
        tri = proj(np.array([a, b, c]))
        x0, y0 = np.maximum(np.floor(tri[:, :2].min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri[:, :2].max(0)).astype(int), N - 1)
        if x1 < x0 or y1 < y0: continue
        X, Y = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
        (ax, ay, az), (bx, by, bz), (cx, cy, cz) = tri
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-12: continue
        l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den; l3 = 1 - l1 - l2
        m = (l1 >= -1e-9) & (l2 >= -1e-9) & (l3 >= -1e-9); Z = l1 * az + l2 * bz + l3 * cz
        zb = z[y0:y1 + 1, x0:x1 + 1]; m &= Z > zb
        zb[m] = Z[m]; col[y0:y1 + 1, x0:x1 + 1][m] = np.clip(shade, 0, 1); ids[y0:y1 + 1, x0:x1 + 1][m] = gid
    edge = np.zeros((N, N), bool)
    for dy, dx in ((0, 1), (1, 0), (1, 1), (1, -1)):
        a_ = ids[max(dy, 0):N, max(dx, 0):N + min(dx, 0)]; b_ = ids[0:N - dy, max(-dx, 0):N - max(dx, 0)]
        d = a_ != b_
        edge[max(dy, 0):N, max(dx, 0):N + min(dx, 0)] |= d; edge[0:N - dy, max(-dx, 0):N - max(dx, 0)] |= d
    e2 = edge.copy()
    for s in range(1, SS + 1):
        e2[s:, :] |= edge[:-s, :]; e2[:, s:] |= edge[:, :-s]
    col[e2] = np.array([0.13, 0.12, 0.12])
    tol = 2e-3 * lim
    yy, xx = np.mgrid[-12 * SS:12 * SS + 1, -12 * SS:12 * SS + 1]
    def disc(px, py, pz, r, colr):
        r = int(r * SS); m = xx[12 * SS - r:12 * SS + r + 1, 12 * SS - r:12 * SS + r + 1] ** 2 + yy[12 * SS - r:12 * SS + r + 1, 12 * SS - r:12 * SS + r + 1] ** 2 <= r * r
        ix, iy = int(px), int(py)
        if not (0 <= ix < N and 0 <= iy < N) or pz < z[iy, ix] - tol: return
        y0, x0 = iy - r, ix - r
        sy, sx = slice(max(y0, 0), min(iy + r + 1, N)), slice(max(x0, 0), min(ix + r + 1, N))
        mm = m[sy.start - y0:sy.stop - y0, sx.start - x0:sx.stop - x0]
        col[sy, sx][mm] = colr
    for p, q, colr, w in segs:
        P = proj(np.array([p, q])); n = int(np.linalg.norm(P[1, :2] - P[0, :2]) / SS) + 2
        for s in np.linspace(0, 1, n * 2):
            X = P[0] + s * (P[1] - P[0]); disc(X[0], X[1], X[2], w / 2, colr)
    for p, colr, r in dots:
        X = proj(np.array([p]))[0]; disc(X[0], X[1], X[2], r, colr)
    return Image.fromarray((col * 255).astype(np.uint8)).resize((size, size), Image.LANCZOS)


def poly_tris(V, faces, colours, gid0):
    """fan triangles of planar polygons (counter-clockwise from outside), one group id per face"""
    out = []
    for i, f in enumerate(faces):
        for k in range(1, len(f) - 1):
            out.append((V[f[0]], V[f[k]], V[f[k + 1]], colours[i], gid0 + i))
    return out
