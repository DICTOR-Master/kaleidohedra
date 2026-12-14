"""Shared helpers for the figures of the heptahedra-networks paper (study 2026-12-14-heptahedra-networks; with Claude (Anthropic)).
Geometry: each cone (O, X, Y, Z) of a parent carries the frame a_k = (2/3)(X_k - O); the cube n + [0,1]^3 is cut by
x0 + x1 + x2 = |n| + 3/2 into the heptahedron H_n (below; 10 corners, a translate of H_0) and the window W_n (above).
Drawing: the house renderer render_cleo.py (solid faces, crisp edges, z-buffer, orthographic). Colours label the two pieces
(heptahedron tan, window slate) or walls; a Platonic solid itself is drawn in its agreed colour (DICTO 14 Dec)."""
import sys, os, itertools, numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
RC = os.path.join(HERE, 'render_cleo.py'); LOGO = os.path.join(HERE, 'dicto-logo.png')
_src = open(RC).read(); _src = _src[:_src.index('fcc = ')]
_argv = sys.argv; sys.argv = [_argv[0], '/dev/null', LOGO]; _g = {}
exec(_src, _g); sys.argv = _argv
faces, view = _g['faces'], _g['view']
def render(pieces, R, lim, center, glass=None, size=900):
    _g['W1'] = _g['H1'] = size
    return _g['render'](pieces, R, lim, center, glass)
TAN = np.array([201, 180, 138]) / 255; SLATE = np.array([122, 140, 160]) / 255
SEAM = (150, 40, 40); CONT = (105, 105, 105)
FB = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; FR = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
FI = next((p for p in ('/usr/share/fonts/truetype/dejavu/DejaVuSans-Oblique.ttf', '/usr/share/fonts/truetype/liberation/LiberationSans-Italic.ttf') if os.path.exists(p)), FR)
def font(sz, bold=False, it=False): return ImageFont.truetype(FB if bold else (FI if it else FR), sz)
PHI = (1 + 5 ** 0.5) / 2

H0 = np.array([(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)] + [p for p in set(itertools.permutations((1, .5, 0)))], float)
W0 = np.array([(1, 1, 1), (1, 1, 0), (1, 0, 1), (0, 1, 1)] + [p for p in set(itertools.permutations((1, .5, 0)))], float)
assert len(H0) == 10 and len(W0) == 10
assert sorted(len(i) for _, i in faces(H0)) == [3, 3, 3, 5, 5, 5, 6]
assert abs(ConvexHull(H0).volume - .5) < 1e-12 and abs(ConvexHull(W0).volume - .5) < 1e-12

def jitter(t):
    """Fuller's jitterbug: corners (0, +-1, +-t) and cyclic shifts; t = 1 cuboctahedron, t = phi icosahedron."""
    P = []
    for a in (1, -1):
        for b in (1, -1):
            q = (0, a, b * t); P += [q, (q[1], q[2], q[0]), (q[2], q[0], q[1])]
    return np.array(P, float)
def ico_faces():
    """the 20 triangles (index triples into jitter(t)), read from the icosahedron; the same triples at every t"""
    V = jitter(PHI); out = []
    for i, j, k in itertools.combinations(range(12), 3):
        if all(abs(np.linalg.norm(V[a] - V[b]) - 2) < 1e-9 for a, b in ((i, j), (j, k), (i, k))):
            n = np.cross(V[j] - V[i], V[k] - V[i]); out.append((i, j, k) if n @ V[i] > 0 else (i, k, j))
    assert len(out) == 20; return out

def cone_pieces(O, X, Y, Z, level, which='both'):
    """pieces of the cone (O, X, Y, Z) whose cubes have |n| <= level: list of (vertices, kind)"""
    A = (2 / 3) * np.array([X - O, Y - O, Z - O]).T
    out = []
    for n in itertools.product(range(level + 1), repeat=3):
        if sum(n) > level: continue
        for P0, kind in ((H0, 'H'), (W0, 'W')):
            if which != 'both' and which != kind: continue
            V = (P0 + np.array(n)) @ A.T + O
            assert abs(ConvexHull(V).volume - .5 * abs(np.linalg.det(A))) < 1e-9
            out.append((V, kind))
    return out

def hullfaces(V):
    return [idx for n, idx in faces(V)]
def cones(V, split):
    """triangular cones as corner triples: faces that are triangles as they are; other faces split from their centre (split='centre')
    or, for the jitterbug, the given triples"""
    out = []
    for idx in hullfaces(V):
        if len(idx) == 3: out.append([V[i] for i in idx])
        else:
            c = V[idx].mean(0)
            for a in range(len(idx)): out.append([c, V[idx[a]], V[idx[(a + 1) % len(idx)]]])
    return out
def classify(C):
    """walls between cones sharing two corners; returns list of (p, q, seam?)"""
    key = lambda p: tuple(np.round(p, 7)); walls = []
    for A, B in itertools.combinations(C, 2):
        ka = {key(p): p for p in A}; kb = {key(p): p for p in B}; sh = set(ka) & set(kb)
        if len(sh) != 2: continue
        X, Y = [ka[k] for k in sh]; Z = [p for k, p in ka.items() if k not in sh][0]; Z2 = [p for k, p in kb.items() if k not in sh][0]
        c = np.linalg.solve(np.array([X, Y, Z]).T, Z2)
        walls.append((X, Y, not np.allclose(c, np.round(c), atol=1e-9)))
    return walls

def draw_walls(V, C, R, lim, size, im):
    """the parent's surface with its cone walls: grey where the lattice continues, dark red at seams (front faces only)"""
    from PIL import ImageDraw
    W = classify(C); dr = ImageDraw.Draw(im); FV = faces(V)
    for X, Y, sm in sorted(W, key=lambda w: w[2]):
        vis = any((R @ n)[2] > 1e-6 for n, idx in FV if abs(n @ X - n @ V[idx[0]]) < 1e-4 and abs(n @ Y - n @ V[idx[0]]) < 1e-4)
        if not vis: continue
        a = proj(R, lim, np.zeros(3), size, X); b = proj(R, lim, np.zeros(3), size, Y)
        dr.line([a[:2], b[:2]], fill=SEAM if sm else CONT, width=9 if sm else 5)
    return W

def proj(R, lim, center, size, p):
    v = (np.asarray(p) - center) @ R.T
    return ((v[0] / lim + 1) * size / 2, (1 - v[1] / lim) * size / 2, v[2])

def sheet(cells, cols, title, cell=460, lab=62, out='out.png', note=None):
    rows = (len(cells) + cols - 1) // cols; top = 52 + (26 if note else 0)
    W = cols * cell + 40; Hh = top + rows * (cell + lab) + 66
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((20, 12), title, fill=(30, 30, 30), font=font(24, True))
    if note: dr.text((20, 44), note, fill=(90, 90, 90), font=font(17, it=True))
    for i, (im, t1, t2) in enumerate(cells):
        r, c = divmod(i, cols); x = 20 + c * cell; y = top + r * (cell + lab)
        if im is not None: cv.paste(im.resize((cell, cell), Image.LANCZOS), (x, y))
        if t1: dr.text((x + 8, y + cell + 2), t1, fill=(30, 30, 30), font=font(16 if cell < 400 else 18, True))
        for li, t in enumerate((t2 or '').split('\n')[:2]): dr.text((x + 8, y + cell + 24 + 17 * li), t, fill=(80, 80, 80), font=font(15))
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((56, 56)); cv.paste(lg, (W - lg.width - 14, Hh - lg.height - 8), lg)
    dr.text((W - lg.width - 210, Hh - 34), 'DICTO · dictospheres.com', fill=(120, 110, 95), font=font(14))
    cv.save(out); return cv
