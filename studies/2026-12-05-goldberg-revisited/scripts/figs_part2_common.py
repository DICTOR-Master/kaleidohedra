# Shared helpers for the figures of Part II (the hexahedra), study 2026-12-05-goldberg-revisited.
# Geometry: the exact constructions of hexahedra.py (Goldberg's, 1976, 1977, 1980; 6-XX-0 ours), Fractions throughout; every
# figure script asserts its geometry exactly before it draws and prints FINAL ok only if every assertion passed.
# Drawing: the house renderer render_cleo.py (solid faces, crisp edges, z-buffer, orthographic), as in Part I's
# render_pentahedra.py. Coordinates are mapped to true space by M with M^T M = G (6-XV is in the equilateral-prism basis).
# Colours label copies (first copy tan, the others a neutral set), never solids. With Claude (Anthropic).
import sys, os, itertools, numpy as np
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import hexahedra as H6
from pentahedra import Piece, disjoint, hrep, from_halfspaces, volume, add, sub, scl, dot, cross, Fv, F, Aff, mapP, d2, congruences
from PIL import Image, ImageDraw, ImageFont

RC = os.environ.get('RENDER_CLEO', os.path.join(HERE, 'render_cleo.py'))
LOGO = os.environ.get('LOGO', os.path.join(HERE, 'dicto-logo.png'))
_src = open(RC).read(); _src = _src[:_src.index('fcc = ')]
_argv = sys.argv; sys.argv = [_argv[0], '/dev/null', LOGO]; _g = {}
exec(_src, _g); sys.argv = _argv
faces, view, _render = _g['faces'], _g['view'], _g['render']

def render(pieces, R, lim, center, glass=None, size=700):
    _g['W1'] = _g['H1'] = size
    return _render(pieces, R, lim, center, glass)

PAL = [np.array(c) / 255 for c in [(201, 180, 138), (122, 140, 160), (150, 170, 128), (196, 140, 128), (168, 150, 190),
                                    (120, 168, 170), (214, 196, 112), (160, 120, 96), (176, 176, 176), (110, 130, 110),
                                    (190, 160, 170), (140, 150, 200)]]
GREY = np.array([210, 210, 210]) / 255
FB = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; FR = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
FI = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Oblique.ttf'
def font(sz, bold=False, it=False): return ImageFont.truetype(FB if bold else (FI if it else FR), sz)

ENT = {e['key']: e for e in H6.ENTRIES}
def Mof(G): return np.linalg.cholesky(np.array([[float(x) for x in r] for r in G])).T
def npts(P, G=None):
    A = np.array([[float(x) for x in p] for p in (P.pts if hasattr(P, 'pts') else P)])
    return A if G is None else A @ Mof(G).T
def piece(key, rep):
    P, _, _ = H6.numeric(ENT[key]['build'], rep); return P
def cert(key, rep): return ENT[key]['cert'](rep)
def Gof(key): return ENT[key].get('G', H6.I3)

def inside(P, Q):
    """every corner of P satisfies every face inequality of Q (exact)"""
    return all(dot(n, p) <= c for n, c in hrep(Q.pts) for p in P.pts)
def hullP(pts):
    """the convex hull as a Piece, corners only (points on edges or faces dropped)"""
    return Piece(from_halfspaces(hrep(Piece(pts).pts)))
def pairwise_disjoint(ps): return all(disjoint(a, b) for a, b in itertools.combinations(ps, 2))
def fills(parent, ps):
    """the pieces lie in the parent, have disjoint interiors and their volumes add up to the parent's: their union is the parent"""
    return all(inside(p, parent) for p in ps) and pairwise_disjoint(ps) and sum(p.vol for p in ps) == parent.vol

def best_view(V, cands=None):
    cands = cands or [(0.72, 0.48, 0.5), (0.5, -0.7, 0.5), (-0.6, 0.6, 0.5), (0.3, 0.8, -0.5), (0.9, 0.1, 0.4), (-0.2, -0.6, 0.77),
                      (0.6, 0.6, -0.5), (-0.8, -0.3, 0.5)]
    best = None
    for d in cands:
        d = np.array(d, float); d /= np.linalg.norm(d); score = 0.0; cnt = 0
        for n, idx in faces(V):
            if n @ d > 0.12:
                Q = V[idx]; ar = 0.5 * np.linalg.norm(sum(np.cross(Q[i], Q[(i + 1) % len(Q)]) for i in range(len(Q))))
                score += ar * (n @ d); cnt += 1
        if best is None or (cnt, score) > best[0]: best = ((cnt, score), d)
    return view(best[1])

def explode(Vs, k, center=None):
    c0 = np.vstack(Vs).mean(0) if center is None else center
    return [V + k * (V.mean(0) - c0) for V in Vs]

def panel(items, R, glass=None, size=700, pad=1.10, center=None, lim=None):
    allv = np.vstack([V for V, _ in items] + ([glass] if glass is not None else []))
    c = allv.mean(0) if center is None else center
    proj = (allv - c) @ R.T
    if lim is None: lim = np.abs(proj[:, :2]).max() * pad
    return render(items, R, lim, c, glass, size)

def sheet(cells, cols, title, cell=420, lab=58, out='out.png', note=None, logo=True, titlesz=24, key=None):
    """cells: list of (PIL image or None, label (bold), sublabel lines). Writes the card with the DICTO mark."""
    rows = (len(cells) + cols - 1) // cols
    top = 52 + (26 if note else 0) + (26 if key else 0)
    W = cols * cell + 40; Hh = top + rows * (cell + lab) + 16 + (50 if logo else 0)
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((20, 12), title, fill=(30, 30, 30), font=font(titlesz, True))
    if note: dr.text((20, 44), note, fill=(90, 90, 90), font=font(17, it=True))
    if key:   # 27 Dec 2026: colour key, list of (tone, ink, label)
        kx, ky = 20, 44 + (26 if note else 0); dr.text((kx, ky), 'Colour key:', fill=(30, 30, 30), font=font(16)); kx += 100
        for tone, ink, lb in key:
            dr.rectangle((kx, ky + 2, kx + 16, ky + 18), fill=tone, outline=(60, 60, 60)); dr.text((kx + 22, ky), lb, fill=ink, font=font(16)); kx += 44 + int(dr.textlength(lb, font=font(16)))
    for i, cl in enumerate(cells):
        im, t1, t2 = cl[:3]; mk = cl[3] if len(cl) > 3 else None
        r, c = divmod(i, cols); x = 20 + c * cell; y = top + r * (cell + lab)
        if im is not None: cv.paste(im.resize((cell, cell), Image.LANCZOS), (x, y))
        if t1: dr.text((x + 8, y + cell + 2), t1, fill=(30, 30, 30), font=font(18, True))
        tl = (t2 or '').split('\n')[:2]
        for li, t in enumerate(tl): dr.text((x + 8, y + cell + 24 + 17 * li), t, fill=(80, 80, 80), font=font(15))
        if mk: dr.text((x + 8, y + cell + 24 + 17 * len(tl)), mk[0].upper(), fill=mk[1], font=font(15))
    if logo:
        lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((56, 56)); cv.paste(lg, (W - lg.width - 14, Hh - lg.height - 8), lg)
        dr.text((W - lg.width - 210, Hh - 34), 'DICTO · dictospheres.com', fill=(120, 110, 95), font=font(14))
    cv.save(out); return cv

def fr(x):
    x = Fr(x); return str(x.numerator).replace('-', '−') if x.denominator == 1 else '%s%d/%d' % ('−' if x < 0 else '', abs(x.numerator), x.denominator)
