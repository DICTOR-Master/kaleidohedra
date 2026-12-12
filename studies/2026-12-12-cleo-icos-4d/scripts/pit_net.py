# The gap plates of one shell of the Cleo-Icos growth with a larger pit drop (DICTO 12 Dec "yes"): which face contacts of the
# exact growth (k = 1: body of 20 + 12 pit stars of 5) open into plates when every pit star is lifted by (k - 1)(2/3)V, which only
# slide, and whether the opened plates enclose every star (a closed net). A contact = two pieces sharing a face with positive area
# (polygon overlap in the common plane); its plate thickness = (k - 1) times the normal component of the relative lift.
# Float pilot (1e-9). With Claude (Anthropic).
import itertools, numpy as np
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
faces = [f for f in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(ico[a] - ico[b]) - 2) < 1e-9 for a, b in itertools.combinations(f, 2))]
O = np.zeros(3)
def piece(f):
    X = [ico[i] for i in f]; pts = [O]
    for i, x in enumerate(X):
        for y in [O] + [X[j] for j in range(3) if j != i]: pts.append(x + (y - x) / 3)
    return np.array(pts)
def facets(P):
    h = ConvexHull(P); out = {}
    for s, e in zip(h.simplices, h.equations): out.setdefault(tuple(np.round(e, 8)), set()).update(s)
    return [(np.array(k[:3]), k[3], P[sorted(v)]) for k, v in out.items()]
pcs = [('body', None, piece(f), np.zeros(3)) for f in faces]
for v in range(12):
    for s in [k for k, f in enumerate(faces) if v in f]:
        pcs.append(('star', v, piece(faces[s]) + 2 * ico[v] / 3, 2 * ico[v] / 3))
F = [facets(P) for _, _, P, _ in pcs]
def proj(pts, n):
    u = np.cross(n, [0.3, 0.7, 0.2]); u /= np.linalg.norm(u); w = np.cross(n, u)
    c = pts.mean(0); ang = np.arctan2((pts - c) @ w, (pts - c) @ u); q = pts[np.argsort(ang)]
    return Polygon([(x @ u, x @ w) for x in q])
contacts = []
for i, j in itertools.combinations(range(len(pcs)), 2):
    if np.linalg.norm(pcs[i][2].mean(0) - pcs[j][2].mean(0)) > 3.5: continue
    for n, d, Pa in F[i]:
        for m, e, Pb in F[j]:
            if np.allclose(n, -m, atol=1e-8) and abs(d + e) < 1e-8:
                a = proj(Pa, n).intersection(proj(Pb, n)).area
                if a > 1e-9: contacts.append((i, j, n, a))
print('face contacts in the exact growth (k = 1):', len(contacts), '; body-star', sum(1 for i, j, _, _ in contacts if pcs[i][0] != pcs[j][0]),
      '; star-star (different pits)', sum(1 for i, j, _, _ in contacts if pcs[i][0] == pcs[j][0] == 'star' and pcs[i][1] != pcs[j][1]),
      '; within one star', sum(1 for i, j, _, _ in contacts if pcs[i][0] == pcs[j][0] == 'star' and pcs[i][1] == pcs[j][1]),
      '; body-body', sum(1 for i, j, _, _ in contacts if pcs[i][0] == pcs[j][0] == 'body'))
opened, slide = [], []
for i, j, n, a in contacts:
    rel = pcs[j][3] - pcs[i][3]; t = rel @ n          # j moves away from i along n (n is i's outward normal) per unit (k - 1)
    if abs(t) < 1e-9: slide.append((i, j, a))
    else: opened.append((i, j, t, a))
print('per unit (k - 1): contacts that open into plates', len(opened), ' (thickness', round(min(t for *_, t, a in opened), 4), 'to', round(max(t for *_, t, a in opened), 4), ');',
      'contacts that only slide', len(slide), ' (body-body and within a star:', sum(1 for i, j, a in slide if (pcs[i][0] == pcs[j][0] == 'body') or (pcs[i][1] == pcs[j][1] and pcs[i][0] == 'star')), ')')
neg = [x for x in opened if x[2] < 0]; print('contacts that would close (overlap):', len(neg))
# is every star enclosed by opened plates? (no sliding contact with a piece outside its own star)
leak = {}
for i, j, a in slide:
    if pcs[i][0] == 'body' and pcs[j][0] == 'body': continue
    if pcs[i][0] == 'star' and pcs[j][0] == 'star' and pcs[i][1] == pcs[j][1]: continue
    leak[(pcs[i][1], pcs[j][1])] = leak.get((pcs[i][1], pcs[j][1]), 0) + a
print('sliding contacts between a star and something outside it:', len(leak), (' -> the plates do NOT enclose every star' if leak else ' -> every star is enclosed by opened plates: a closed net'))
vol_plates = sum(t * a for *_, t, a in opened)
print('plate volume per unit (k - 1) (sum of thickness x area, small k):', round(vol_plates, 6))
