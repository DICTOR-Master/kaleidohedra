# Meteorite iron (DICTO 7 Dec 2026: "let's follow it where it leads"): the fcc taenite | bcc kamacite interface in the Nishiyama-
# Wassermann orientation (fcc (111) || bcc (110), fcc [1-10] || bcc [001]). With Claude (Anthropic). Float.
# Lattice constants: taenite a = 3.59 A, kamacite a = 2.866 A (typical meteoritic Fe-Ni values; to cite at use). Interface plane z = 0:
# fcc below, bcc above, interface gap = mean of the two layer spacings. Question: do the Voronoi cells of the interface atoms form a
# FINITE catalogue (count levels off as the patch grows) or an endless variety (count grows with the patch: incommensurate)?
# Control: the same code with a commensurate made-up bcc constant must level off.
import itertools, sys, numpy as np
from scipy.spatial import HalfspaceIntersection
def fcc_layers(a, R, nl):
    u = a / 2 ** .5 * np.array([1, 0, 0.]); v = a / 2 ** .5 * np.array([.5, 3 ** .5 / 2, 0]); dz = a / 3 ** .5
    shift = [np.zeros(3), (u + v) / 3, 2 * (u + v) / 3]; pts = []
    for k in range(nl):
        for m, n in itertools.product(range(-R, R + 1), repeat=2): pts.append(m * u + n * v + shift[k % 3] - np.array([0, 0, k * dz]))
    return np.array(pts), dz
def bcc_layers(a, R, nl):
    # bcc (110) planes: centred rectangle a (x = bcc [001]) by a*sqrt2 (y = bcc [1-10]); successive planes shifted by (0, a*sqrt2/2),
    # spacing a/sqrt2 (from the bcc points: integer or all-half-integer coordinates, planes x + y = k)
    u = np.array([a, 0, 0.]); v = np.array([0, a * 2 ** .5, 0.]); dz = a / 2 ** .5; pts = []
    for k in range(nl):
        off = np.array([0, (k % 2) * a * 2 ** .5 / 2, 0])
        for m, n in itertools.product(range(-R, R + 1), repeat=2):
            for c in (np.zeros(3), np.array([a / 2, a * 2 ** .5 / 2, 0])): pts.append(m * u + n * v + c + off + np.array([0, 0, k * dz]))
    return np.array(pts), dz
def fcc_above(a, R, nl):
    F, dz = fcc_layers(a, R, nl + 3); F = F[F[:, 2] < -2.5 * dz]                     # take 3 more layers and lift them above
    return F + np.array([0, 0, (nl + 3) * dz]), dz
def count(af, ab, R):
    F, dzf = fcc_layers(af, R + 6, 3)
    if ab is None: B, dzb = fcc_above(af, R + 6, 3); B = B - np.array([0, 0, B[:, 2].min() - dzf]); gap = 0
    else: B, dzb = bcc_layers(ab, int((R + 6) * af / ab) + 2, 3); gap = (dzf + dzb) / 2; B = B + np.array([0, 0, gap])
    P = np.vstack([F, B]); sigs = set(); n = 0
    iface = [i for i in range(len(F)) if abs(F[i][2]) < 1e-9 and np.linalg.norm(F[i][:2]) < R * af / 2 ** .5]
    for i in iface:
        c = P[i]; Q = P[(np.linalg.norm(P - c, axis=1) < 2.2 * af) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
        nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
        try: V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
        except Exception: continue
        U = np.unique(np.round(V, 6), axis=0); s = tuple(np.round(sorted(np.linalg.norm(U, axis=1)), 3)); sigs.add(s); n += 1
    return n, len(sigs)
ok = True
for label, ab in (('meteorite (taenite 3.59, kamacite 2.866)', 2.866), ('CONTROL fcc continued above (must give a small fixed catalogue)', None)):
    rows = []
    for R in (3, 5, 7):
        n, k = count(3.59, ab, R); rows.append((R, n, k))
    print(label + ': ' + '; '.join(f'patch R={R}: {n} interface atoms, {k} distinct cells' for R, n, k in rows), flush=True)
    if 'CONTROL' in label: ok = rows[-1][2] == rows[1][2] and rows[-1][2] <= 3
print('FINAL ok' if ok else 'FINAL FAIL (control did not level off)')
