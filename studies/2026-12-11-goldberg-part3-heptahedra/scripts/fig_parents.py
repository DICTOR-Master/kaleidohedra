"""Part III figure (13 Dec 2026; with Claude (Anthropic)): heptahedra put back into the solids they are cut from (the
halves-and-parts route of Section 3.1). Four cases, each with the piece and its images under symmetries of the parent:
7-XVII, half of the rhombohedron (r, s, s), (s, r, s), (s, s, r) at r = 3, s = 1, by its centre plane normal to the 3-fold
axis (the other half by the point reflection in the centre); 7-XV, half of the rhombic honeycomb cell (5 Dec construction,
lam = 3/2, L = 1; the other half by the mirror x = 0); 7-XIII, a third of the skewed double bee-cell (5 Dec construction,
H = 3, s = 1, s2 = 2, hexagonal frame; the others by turns of 120 degrees about the axis); 7-XVIII, a quarter of the 1981
cell (a = 1, u = 0.3, v = 0.7; the others by the rotoreflection (x, y, z) -> (-y, x, -z) and its powers). Checks: every
copy has the counts of the piece, lies in the parent, and the volumes of the copies add up to the parent's (so they fill it
without overlap). Left: assembled, copies in neutral colours; right: pulled apart. Writes FIG-p3-parents.png. FINAL ok."""
import sys, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
import heptahedra as H7
from scipy.spatial import ConvexHull, Delaunay
gsrc = open('gallery_supplement.py').read(); exec(gsrc[:gsrc.index('out = {}; ok = True')])
s3 = np.sqrt(3)
def cell(H, a=1.0, u=0.3, v=0.7, p=1.0, q=1.0):                              # as gallery_supplement.py (t18_pilot.py)
    h2 = H / 2; P = [(0, 0, h2 + a), (0, 0, -h2 - a)]
    for c in [(p, 0), (-p, 0), (0, q), (0, -q)]: P += [(c[0], c[1], h2), (c[0], c[1], -h2)]
    for x, y in [(p / 2, q / 2), (-p / 2, -q / 2)]: P += [(x, y, h2 + u), (x, y, -h2 - v)]
    for x, y in [(p / 2, -q / 2), (-p / 2, q / 2)]: P += [(x, y, h2 + v), (x, y, -h2 - u)]
    return np.array(P, float)
def hexmap(P): return np.array([[p[0] + p[1] / 2, p[1] * s3 / 2, p[2]] for p in P])
def rotz(a): c, s = np.cos(a), np.sin(a); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
def num(build, rep, G=None):
    P, _, _ = H7.numeric(build, rep); return npts(P)
CASES = []
r, s = 3.0, 1.0; U = np.array([[r, s, s], [s, r, s], [s, s, r]])
RH = np.array([a * U[0] + b * U[1] + c * U[2] for a in (0, 1) for b in (0, 1) for c in (0, 1)]); cen = RH.mean(0)
Q17 = clip(RH, np.array([1.0, 1, 1]) / s3, cen @ np.array([1.0, 1, 1]) / s3)
CASES.append(('7-XVII: half of a rhombohedron', RH, [Q17, 2 * cen - Q17]))
Q15 = num(H7.ENTRIES[[e['key'] for e in H7.ENTRIES].index('7-XV')]['build'], (Fr(3, 2), Fr(1)))
CASES.append(('7-XV: half of the rhombic honeycomb cell', None, [Q15, Q15 * np.array([-1, 1, 1])]))
Q13 = hexmap(num(H7.c_7XIII, (Fr(3), Fr(1), Fr(2))))
CASES.append(('7-XIII: a third of the skewed double bee-cell', hexmap(np.array([[float(x) for x in p] for p in H7.bee_cell(3, 1, 2)])), [Q13 @ rotz(2 * np.pi * j / 3).T for j in range(3)]))
C18 = cell(1.0, 1.0, 0.3, 0.7); C18 = C18[ConvexHull(C18).vertices]
Q18 = clip(clip(C18, np.array([-1.0, 0, 0]), 0), np.array([0, -1.0, 0]), 0)
S4 = np.array([[0, -1, 0], [1, 0, 0], [0, 0, -1.0]])
CASES.append(('7-XVIII: a quarter of the 1981 cell', C18, [Q18 @ np.linalg.matrix_power(S4, j).T for j in range(4)]))
# 27 Dec 2026 (DICTO: reconstructions and doubtful constructions in different colours, clearly labelled): marked pieces
MARK = {'7-XV': 'recon', '7-XV-0': 'recon', '7-XVIII': 'reading', '7-XVIII-0': 'reading'}
KIND = {'recon': ((150, 176, 212), (40, 70, 130), 'our reconstruction'), 'reading': ((190, 168, 212), (90, 55, 130), 'our reading of his text')}
ok = True; rows = []
for name, parent, copies in CASES:
    if parent is None: parent = np.vstack(copies)
    hp = ConvexHull(parent); vol = hp.volume; tri = Delaunay(parent[hp.vertices])
    c0 = counts(copies[0]); vs = [ConvexHull(Q).volume for Q in copies]
    inside = all((tri.find_simplex(Q, tol=1e-9) >= 0).all() for Q in copies)
    good = all(counts(Q) == c0 for Q in copies) and inside and abs(sum(vs) - vol) < 1e-9 * vol and c0[1] == 7
    print(name, 'piece', c0, 'copies', len(copies), 'sum of volumes', round(sum(vs), 9), 'parent', round(vol, 9), 'inside', inside, 'ok' if good else 'FAIL'); ok &= good
    rows.append((name, parent, copies))
T = 420; HD = 50; W = 40 + 2 * T; Hh = 80 + len(rows) * (HD + T) + 40
cv = Image.new('RGB', (W * 2 // 2 + 0, Hh), 'white')
cv = Image.new('RGB', (2 * W, (len(rows) + 1) // 2 * (HD + T) + 120), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 16), 'Pieces in their parents: assembled and pulled apart', fill=(30, 30, 30), font=font(32, True))
for i, (name, parent, copies) in enumerate(rows):
    x0 = 20 + (i % 2) * W; y0 = 80 + (i // 2) * (HD + T)
    dr.text((x0 + 4, y0 + 4), name, fill=(30, 30, 30), font=font(24, True))
    mk = MARK.get(name.split(':')[0])
    if mk: dr.text((x0 + 14 + dr.textlength(name, font=font(24, True)), y0 + 6), KIND[mk][2].upper(), fill=KIND[mk][1], font=font(20, True))
    R = view(np.array([0.5, -0.6, 0.62]) / np.linalg.norm([0.5, -0.6, 0.62])) if '7-XIII' in name else best_view(parent); cols = [np.array(KIND[mk][0]) / 255 if mk else PAL[0]] + [np.array(g) / 255 for g in ((190, 190, 186), (165, 165, 160), (140, 140, 136))][:len(copies) - 1]   # copies grey: colour marks only the piece
    ex = explode(copies, 1.0 if ('7-XIII' in name or '7-XVIII' in name) else 0.55)
    lim = max(np.abs(((V - parent.mean(0)) @ R.T)[:, :2]).max() for V in ex) * 1.08
    a = render([(V, c) for V, c in zip(copies, cols)], R, lim, parent.mean(0), size=520)
    b = render([(V, c) for V, c in zip(ex, cols)], R, lim, parent.mean(0), size=520)
    cv.paste(a.resize((T, T), Image.LANCZOS), (x0, y0 + HD)); cv.paste(b.resize((T, T), Image.LANCZOS), (x0 + T, y0 + HD))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 16, cv.height - lg.height - 10), lg)
cv.save(OUT); print('FINAL ok' if ok else 'FINAL FAIL')
