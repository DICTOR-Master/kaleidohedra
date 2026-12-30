# Figure 5 of "From Cube to C60" (30 Dec 2026; with Claude (Anthropic)): the flat pieces of the five Platonic solids (Section 6).
# Successor of the study render render_flat_five.py. Rows 1-2: the flat pieces and their bodies, from flat_five_geom.json, written by
# the study script flat_five.py (exact arithmetic, exported in floating point). Row 3: the two corner cuts on the centre tetrahedron,
# from the solids' exact corner coordinates (as in flat_five.py: T (1,1,1)..., O the unit points, C (+-1,+-1,+-1), I the cyclic
# permutations of (0,+-1,+-phi), D the cube corners and the cyclic permutations of (0,+-phi,+-1/phi)); drawn in floating point only.
# Parallel cut (#126): through the third-points of the outer edges at a corner X, parallel to the face opposite X, meeting OX at t = 2/3.
# Square cut (the flat pieces): through the same third-point of the edge X X', square to OX, meeting it at t = (2 + cos gamma)/3.
# usage: python fig_flat_five.py flat_five_geom.json OUTDIR MARK.png
import sys, json, itertools
import numpy as np
from figkit import *

G = json.load(open(sys.argv[1])); OUT, MARK = sys.argv[2], sys.argv[3]
phi = (1 + 5 ** 0.5) / 2
def cyc(v): return [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
SOL = {'T': ([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], (-1, -1, -1)),
       'O': ([tuple(s * (k == i) for k in range(3)) for i in range(3) for s in (1, -1)], (1, 1, 1)),
       'C': (list(itertools.product((1, -1), repeat=3)), (0, 0, 1)),
       'I': ([q for a in (1, -1) for b in (1, -1) for q in cyc((0, a, b * phi))], (phi, 0, 2 * phi + 1)),
       'D': (list(itertools.product((1, -1), repeat=3)) + [q for a in (1, -1) for b in (1, -1) for q in cyc((0, a * phi, b / phi))], (0, 1, phi))}
TXT = {'D': ('D  dodecahedron', '11 faces, the Third-Truncated-Dodecahedron Hendecahedron; 12 fill the dodecahedron truncated at one third', 'square cut t = 0.915', 'fills space: no'),
       'I': ('I  icosahedron', '7 faces, the C60 Heptahedron; 20 fill the truncated icosahedron', 'square cut t = 0.816', 'fills space: no'),
       'C': ('C  cube', '9 faces, the Third-Truncated-Cube Enneahedron; 6 fill the cube truncated at one third', 'square cut t = 7/9', 'fills space: no'),
       'T': ('T  tetrahedron', '7 faces, the Truncated-Tetrahedron Heptahedron; 4 fill the truncated tetrahedron', 'square cut t = 5/9', 'fills space: no'),
       'O': ('O  octahedron', '7 faces, the DICTO Octahedron Heptahedron (the half-cube); 8 fill the truncated octahedron', 'the two cuts coincide, t = 2/3', 'fills space: yes')}
GREY_CUT = np.array((0.30, 0.30, 0.34))
def hwrap(dr, text, f, width):
    """wrap() that may also break a long hyphenated name after a hyphen (the piece names of Section 6)"""
    toks = []
    for wd in text.split(' '):
        parts = wd.split('-')
        toks += [(p + '-', False) for p in parts[:-1]] + [(parts[-1], True)]
    out, cur, sp = [], '', False
    for tok, ends in toks:
        t = cur + (' ' if sp and cur else '') + tok
        if dr.textlength(t, font=f) <= width or not cur: cur = t
        else: out.append(cur); cur = tok
        sp = ends
    out.append(cur)
    for ln in out: assert dr.textlength(ln, font=f) <= width + 1, ln
    return out


def face_of(key):
    V, u = SOL[key]; V = np.array(V, float); u = np.array(u, float)
    m = V @ u; F = V[np.abs(m - m.max()) < 1e-9]
    c = F.mean(0); e1 = F[0] - c; e2 = np.cross(u, e1)
    return F[np.argsort([np.arctan2((p - c) @ e2, (p - c) @ e1) for p in F])], u

def section(tet, n, h):
    """the polygon in which the plane n.x = h meets the tetrahedron"""
    P = []
    for a, b in itertools.combinations(tet, 2):
        da, db = n @ a - h, n @ b - h
        if abs(da) < 1e-12: P.append(a)
        if da * db < -1e-18: P.append(a + (b - a) * da / (da - db))
    P = np.unique(np.round(np.array(P), 12), axis=0); c = P.mean(0)
    e1 = P[0] - c; e2 = np.cross(n, e1)
    return P[np.argsort([np.arctan2((p - c) @ e2, (p - c) @ e1) for p in P])]

def clip(P, n, h):
    """the part of the convex polygon P with n.x >= h (Sutherland-Hodgman)"""
    out = []
    for i in range(len(P)):
        a, b = P[i], P[(i + 1) % len(P)]; da, db = n @ a - h, n @ b - h
        if da >= -1e-12: out.append(a)
        if da * db < -1e-18: out.append(a + (b - a) * da / (da - db))
    return np.array(out) if len(out) >= 3 else None

cv = Canvas(2300, 'Flat pieces for all five Platonic solids',
            'Row 1: each flat piece. Row 2: the piece in its body (glass). Row 3: one corner X of the centre tetrahedron (glass), '
            'cut parallel to the opposite face (colour, t = 2/3) and square to the axis OX (grey)', MARK, COL['D'])
Y0 = cv.top + 70; CW = (W - 120) / 5; RH = 470
for i, key in enumerate('DICTO'):
    x0 = 60 + i * CW; col = rgb(COL[key]); g = G[f'{key}_third']
    cv.dr.text((x0 + CW / 2, Y0 - 66), TXT[key][0], fill=tuple(int(c * 0.72) for c in COL[key]), font=font(46, True), anchor='ma')
    P = np.array(g['pts']); faces = [P[f] for f in g['faces']]; B = np.array(g['body_pts']); bfaces = [B[f] for f in g['body_faces']]
    Fc, u = face_of(key)
    ROT = axis_frame(max(faces, key=len).mean(0), max(faces, key=len)[0])
    R = view(22, 35, pre=ROT)
    s = Scene(); s.solid(faces, col); s.point((0, 0, 0), size=14, top=False)
    cv.panel(x0, Y0, CW, RH, lambda w, h, s=s, R=R: render(s, R, w, h))
    s = Scene(); s.glass(bfaces, alpha=0.22, enclosing=True, lw=1.1); s.solid(faces, col)
    cv.panel(x0, Y0 + RH, CW, RH, lambda w, h, s=s, R=R: render(s, R, w, h))
    # row 3: the centre tetrahedron, one corner X, the two cut planes
    if key in 'TOI': tet = [np.zeros(3), Fc[0], Fc[1], Fc[2]]; opp = np.cross(Fc[1], Fc[2])
    else: fc = Fc.mean(0); tet = [np.zeros(3), Fc[0], Fc[1], fc]; opp = np.cross(fc, Fc[1])
    X, Xn = Fc[0], Fc[1]
    par = section(tet, opp, opp @ (2 / 3 * X)); sq = section(tet, X, X @ (X + (Xn - X) / 3))
    tsq = (X @ (X + (Xn - X) / 3)) / (X @ X)
    T0 = 0.45; nX, hX = X, T0 * (X @ X)                    # keep the corner region t >= 0.45 of the tetrahedron
    tf = [q for q in (clip(np.array(f), nX, hX) for f in itertools.combinations(tet, 3)) if q is not None] + [section(tet, nX, hX)]
    s = Scene(); s.glass(tf, alpha=0.3, enclosing=True, lw=1.4)
    s.line([T0 * X, X], col=(0.2, 0.2, 0.25), lw=2.4, ls='--', top=True)
    s.point(2 / 3 * X, size=13, col=tuple(col * 0.8), top=True); s.point(tsq * X, size=13, col=tuple(GREY_CUT), top=True)
    same = abs(tsq - 2 / 3) < 1e-9
    s.solid([par], col, alpha=0.9, lw=2.0, shade=False)
    if not same: s.solid([sq], GREY_CUT, alpha=0.55, lw=2.0, shade=False)
    s.point(X, size=12, top=True); s.point(T0 * X, size=1, top=True)
    s.text(X, 'X', size=40, offset=(0, 40), box=False, bold=True)
    R3 = view(20, -60, pre=axis_frame(X, Xn - X))
    cv.panel(x0, Y0 + 2 * RH, CW, RH, lambda w, h, s=s, R=R3: render(s, R, w, h))
    yy = Y0 + 3 * RH + 15
    for k, ln in enumerate(TXT[key][1:]):
        for part in hwrap(cv.dr, ln, font(38, k == 2), CW - 24):
            cv.dr.text((x0 + CW / 2, yy), part, fill=(60, 60, 65) if k < 2 else (20, 20, 25), font=font(38, k == 2), anchor='ma'); yy += 47
        yy += 8
    print(key, 'square cut t =', round(tsq, 6))
e = cv.save(f'{OUT}/fig5-flat-five.png'); print('figure 5 panels touching their edge:', e); assert not any(e)
print('FINAL ok (figure 5 written)')
