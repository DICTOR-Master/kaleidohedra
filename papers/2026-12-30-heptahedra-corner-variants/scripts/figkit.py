# figkit: the drawing kit shared by the figure scripts of the DICTO papers (copied from "From Cube to C60", 30 Dec 2026; with Claude (Anthropic)).
# Gold-standard figure rules (DICTO; model paper #43 v3): solid pieces in the element colours, see-through crystal (about 0.3
# opacity, light edges) for helper and outer layers, pull-apart views where pieces nest, each object scaled to fill its panel,
# no panel touching the canvas edge, text legible at print size, the DICTO mark on every figure.
# Drawing only: orthographic projection, painter's order, back faces of opaque solids culled; coordinates come from the
# exact study geometry and are converted to floating point here, for drawing.
import io, textwrap
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
from PIL import Image, ImageDraw, ImageFont

COL = {'D': (138, 92, 196), 'I': (58, 112, 205), 'C': (72, 142, 72), 'T': (205, 62, 40), 'O': (232, 200, 82)}
def rgb(c): return np.array(c, float) / 255
GLASS = np.array((0.80, 0.84, 0.88))          # see-through crystal tint
GLASS_EC = (0.50, 0.54, 0.58)
INK = (0.10, 0.10, 0.12)

# print scale: the canvas is W = 2400 px wide and prints at the full text width (176 mm), so 1 px = 0.073 mm;
# 40 px text is about 8 pt, the size of the caption text.
W = 2400
FONT = 'DejaVuSans.ttf'; BOLD = 'DejaVuSans-Bold.ttf'
def font(size, bold=False):
    for d in ('', '/usr/share/fonts/truetype/dejavu/'):
        try: return ImageFont.truetype(d + (BOLD if bold else FONT), size)
        except OSError: pass
    raise SystemExit('DejaVu fonts not found')

def view(elev, azim, pre=None):
    """rows: screen x, screen y, toward the viewer (matplotlib's elev/azim convention); pre: a world rotation applied first"""
    e, a = np.radians(elev), np.radians(azim)
    z = np.array([np.cos(e) * np.cos(a), np.cos(e) * np.sin(a), np.sin(e)])
    x = np.array([-np.sin(a), np.cos(a), 0.0]); y = np.cross(z, x)
    R = np.vstack([x, y, z])
    return R if pre is None else R @ pre

def axis_frame(axis, side):
    """a rotation taking `axis` to +z and the component of `side` normal to it to +x"""
    a = np.asarray(axis, float); a = a / np.linalg.norm(a)
    s = np.asarray(side, float); u = s - a * s.dot(a); u /= np.linalg.norm(u)
    return np.vstack([u, np.cross(a, u), a])

def newell(P):
    n = np.zeros(3)
    for i in range(len(P)):
        p, q = P[i], P[(i + 1) % len(P)]
        n += np.array([(p[1] - q[1]) * (p[2] + q[2]), (p[2] - q[2]) * (p[0] + q[0]), (p[0] - q[0]) * (p[1] + q[1])])
    return n / (np.linalg.norm(n) or 1)

def hull_faces(V):
    """faces of the convex hull of V, coplanar triangles merged, each ordered round its centre"""
    from scipy.spatial import ConvexHull
    V = np.asarray(V, float); h = ConvexHull(V); out = {}
    for s, eq in zip(h.simplices, h.equations):
        out.setdefault(tuple(np.round(eq, 6)), set()).update(s)
    F = []
    for k, idx in out.items():
        P = V[sorted(idx)]; c = P.mean(0); n = np.array(k[:3])
        e1 = P[0] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
        F.append(P[np.argsort([np.arctan2((p - c) @ e2, (p - c) @ e1) for p in P])])
    return F

class Scene:
    def __init__(s): s.items = []; s.texts = []; s.extra = []
    def solid(s, faces, col, alpha=1.0, ec=INK, lw=1.6, centre=None, shift=None, layer=None, tone=None, shade=True):
        """faces: list of (k,3) arrays of one convex solid (or of one surface with `centre` inside); tone(face) -> colour or None"""
        faces = [np.asarray(f, float) for f in faces]
        c = np.vstack(faces).mean(0) if centre is None else np.asarray(centre, float)
        sh = np.zeros(3) if shift is None else np.asarray(shift, float)
        for P in faces:
            n = newell(P)
            if n @ (P.mean(0) - c) < 0: n = -n
            fc = col if tone is None or tone(P) is None else tone(P)
            s.items.append(dict(kind='poly', P=P + sh, n=n, col=np.asarray(fc, float), alpha=alpha, ec=ec, lw=lw,
                                opaque=alpha >= 0.999, layer=layer, shade=shade))
    def glass(s, faces, alpha=0.3, enclosing=False, lw=1.0, col=GLASS, ec=GLASS_EC, centre=None, shift=None):
        s.solid(faces, col, alpha=alpha, ec=ec, lw=lw, centre=centre, shift=shift, layer='enclose' if enclosing else None)
    def line(s, P, col=INK, lw=2.0, ls='-', top=False):
        s.items.append(dict(kind='line', P=np.asarray(P, float), col=col, lw=lw, ls=ls, top=top))
    def point(s, p, col=INK, size=14, ec='white', top=True, marker='o', lw=2.0):
        s.items.append(dict(kind='point', P=np.asarray(p, float)[None], col=col, size=size, ec=ec, top=top, marker=marker, lw=lw))
    def text(s, p, txt, size=40, offset=(0, 0), box=True, col=INK, ha='center', va='center', bold=False, leader=False):
        s.texts.append(dict(p=np.asarray(p, float), txt=txt, size=size, off=offset, box=box, col=col, ha=ha, va=va, bold=bold, leader=leader))
    def bound(s, p):
        """an extra point to keep inside the panel (room for a label)"""
        s.extra.append(np.asarray(p, float))

LIGHT = np.array([-0.45, 0.55, 0.70]); LIGHT /= np.linalg.norm(LIGHT)

def frame(scene, R, scale):
    """bounding box in pixels (origin at the projected world origin) of the geometry and of the label boxes, at `scale` px per unit"""
    pts = [it['P'] for it in scene.items] + [e[None] for e in scene.extra]
    Q = np.vstack(pts) @ R.T * scale; lo, hi = Q[:, :2].min(0), Q[:, :2].max(0)
    for t in scene.texts:
        q = (R @ t['p'])[:2] * scale + np.array(t['off'], float)
        hw, hh = 0.31 * t['size'] * len(t['txt']) + 12, 0.62 * t['size']
        dx = {'center': (-hw, hw), 'left': (0, 2 * hw), 'right': (-2 * hw, 0)}[t['ha']]
        dy = {'center': (-hh, hh), 'bottom': (0, 2 * hh), 'top': (-2 * hh, 0)}[t['va']]
        lo = np.minimum(lo, q + np.array([dx[0], dy[0]])); hi = np.maximum(hi, q + np.array([dx[1], dy[1]]))
    return lo, hi

def fit_scale(scenes, R, w, h, pad=0.04):
    """largest scale at which every scene fits w x h with the pad (labels keep their pixel size)"""
    a, b = 1e-3, 1e6
    for _ in range(60):
        m = (a * b) ** 0.5
        ok = all(np.all(np.subtract(*frame(sc, R, m)[::-1]) <= (1 - 2 * pad) * np.array([w, h])) for sc in scenes)
        a, b = (m, b) if ok else (a, m)
    return a
def render(scene, R, w, h, scale=None, pad=0.04):
    """scene drawn into a w x h image (pixels), scaled to fill it unless `scale` (px per unit) is given; white background"""
    if scale is None: scale = fit_scale([scene], R, w, h, pad)
    lo, hi = frame(scene, R, scale); c = (lo + hi) / 2 / scale
    fig = plt.figure(figsize=(w / 100, h / 100), dpi=100); ax = fig.add_axes([0, 0, 1, 1]); ax.set_axis_off()
    ax.set_xlim(c[0] - w / 2 / scale, c[0] + w / 2 / scale); ax.set_ylim(c[1] - h / 2 / scale, c[1] + h / 2 / scale)
    ax.set_aspect('equal'); pt = 72 / 100
    draw = []
    for it in scene.items:
        Q = it['P'] @ R.T
        if it['kind'] == 'poly':
            ns = R @ it['n']; front = ns[2] > 0
            if it['opaque'] and not front: continue
            lay = 1
            if it['layer'] == 'enclose': lay = 2 if front else 0
            col = it['col']
            if it['shade']:
                k = 0.62 + 0.38 * max(0.0, ns @ LIGHT) if front else 0.80
                col = np.clip(col * k + (1 - k) * 0.08 * np.ones(3), 0, 1) if it['opaque'] else np.clip(col * (0.85 + 0.15 * k), 0, 1)
            draw.append((lay, Q[:, 2].mean(), 'poly', Q, col, it))
        elif it['kind'] == 'line':
            draw.append((3 if it['top'] else 1, Q[:, 2].max() + 1e-6, 'line', Q, None, it))
        else:
            draw.append((4 if it['top'] else 1, Q[0, 2] + 1e-6, 'point', Q, None, it))
    draw.sort(key=lambda d: (d[0], d[1]))
    for z, (lay, dep, kind, Q, col, it) in enumerate(draw):
        if kind == 'poly':
            ax.add_patch(Polygon(Q[:, :2], closed=True, fc=(*col, it['alpha']), ec=it['ec'], lw=it['lw'] * pt, joinstyle='round', zorder=z))
        elif kind == 'line':
            ax.plot(Q[:, 0], Q[:, 1], color=it['col'], lw=it['lw'] * pt, ls=it['ls'], zorder=z, solid_capstyle='round')
        else:
            ax.scatter(Q[:, 0], Q[:, 1], s=(it['size'] * pt) ** 2, c=[it['col']], edgecolors=it['ec'], linewidths=it['lw'] * pt,
                       marker=it['marker'], zorder=z)
    for t in scene.texts:
        q = R @ t['p']
        ax.annotate(t['txt'], (q[0], q[1]), xytext=t['off'], textcoords='offset pixels', fontsize=t['size'] * pt, color=t['col'],
                    ha=t['ha'], va=t['va'], zorder=10 ** 6, fontweight='bold' if t['bold'] else 'normal',
                    bbox=dict(boxstyle='round,pad=0.18', fc='white', ec='none', alpha=0.85) if t['box'] else None,
                    arrowprops=dict(arrowstyle='-', lw=1.6 * pt, color=t['col'], shrinkA=2, shrinkB=0) if t['leader'] else None)
    buf = io.BytesIO(); fig.savefig(buf, format='png', facecolor='white'); plt.close(fig); buf.seek(0)
    im = Image.open(buf).convert('RGB')
    # the panel must not touch its own canvas edge (it would be clipped)
    a = np.asarray(im).astype(int); ink = (np.abs(a - 255).sum(-1) > 30)
    edge = ink[0].any() or ink[-1].any() or ink[:, 0].any() or ink[:, -1].any()
    return im, edge

class Canvas:
    """white canvas W px wide: title, subtitle, panels with labels below, footer with the DICTO mark"""
    def __init__(s, height, title, subtitle, mark_png, mark_col):
        s.im = Image.new('RGB', (W, height), 'white'); s.dr = ImageDraw.Draw(s.im); s.edges = []
        s.dr.text((60, 40), title, fill=(25, 25, 30), font=font(64, True))
        y = 40 + 84
        for ln in wrap(s.dr, subtitle, font(40), W - 120):
            s.dr.text((60, y), ln, fill=(85, 85, 90), font=font(40)); y += 52
        s.top = y + 30
        # footer: the DICTO mark (gold emblem) and "DICTO · dictospheres.com" in a colour of the figure
        mk = Image.open(mark_png).convert('RGBA'); mk.thumbnail((110, 110))
        txt = 'DICTO · dictospheres.com'; f = font(40)
        tw = s.dr.textlength(txt, font=f)
        x = W - 60 - tw; yb = height - 40 - mk.height
        s.im.paste(mk, (int(x - mk.width - 20), yb), mk)
        s.dr.text((x, yb + mk.height / 2), txt, fill=tuple(int(c) for c in mark_col), font=f, anchor='lm')
        s.bottom = yb - 20
    def panel(s, x, y, w, h, img_fn, label='', sub='', lab_col=(20, 20, 25), lh=0):
        """img_fn(w, h) -> (image, touches_edge); label (bold) and sub-label wrapped under the image"""
        fb, fs = font(44, True), font(38)
        L = wrap(s.dr, label, fb, w - 20) if label else []
        S = wrap(s.dr, sub, fs, w - 20) if sub else []
        lh = max(lh, len(L) * 54 + len(S) * 47 + (16 if L or S else 0))
        im, edge = img_fn(int(w), int(h - lh)); s.edges.append(edge)
        s.im.paste(im, (int(x), int(y)))
        yy = y + h - lh + 10
        for ln in L: s.dr.text((x + w / 2, yy), ln, fill=lab_col, font=fb, anchor='ma'); yy += 54
        for ln in S: s.dr.text((x + w / 2, yy), ln, fill=(70, 70, 75), font=fs, anchor='ma'); yy += 47
    def save(s, path):
        s.im.save(path, optimize=True)
        return s.edges

def wrap(dr, text, f, width):
    out = []
    for para in text.split('\n'):
        words = para.split(' '); cur = ''
        for wd in words:
            t = (cur + ' ' + wd).strip()
            if dr.textlength(t, font=f) <= width or not cur: cur = t
            else: out.append(cur); cur = wd
        out.append(cur)
    for ln in out: assert dr.textlength(ln, font=f) <= width + 1, ln
    return out

def label_once(scene, faces, R, kinds, names, dist=100, size=38):
    """name one face of each kind (by corner count) in `kinds`, the one turned most to the viewer, set off outward with a leader line"""
    c = np.vstack(faces).mean(0); cs = (R @ c)[:2]
    for k in kinds:
        best = None
        for P in faces:
            if len(P) != k: continue
            n = newell(P); n = n if n @ (P.mean(0) - c) > 0 else -n; f = (R @ n)[2]
            if f > 0.15 and (best is None or f > best[0]): best = (f, P)
        if best is None: continue
        P = best[1]; q = (R @ P.mean(0))[:2] - cs; q = q / (np.linalg.norm(q) or 1)
        scene.text(P.mean(0), names[k], size=size, offset=tuple(dist * q), leader=True)
