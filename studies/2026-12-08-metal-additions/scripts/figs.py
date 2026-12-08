# DICTO · dictospheres.com — figures for "A Key for the Close-Packed Stackings" (DICTO 8 Dec 2026: "metal needs much more substance
# and research"). With Claude (Anthropic). House renderer (2026-12-04-ekp-vacuus render3d.py) through the lattice-cell-figures helpers
# (common.py: neutral label palette KIND, mesh parts, frame); scenes written to ../renders/html/m<N>.html, shot by shots.sh, composed
# by compose.py. Geometry from the exact scripts (cpx.py, exact_key.py, exact_hepta.py, exact_bain.py): every rendered corner is an
# exact corner converted to floats once; asserts below check what each panel claims.
#   m1  the keyed cells: RD and TRD at the ideal ratio (key P + D) and stretched, t = 25/16 (key D)
#   m2  placements on one face: a real between contact and its half-turn (tilted); a real in-plane RD contact and a diagonal mirror (tilted)
#   m3  words built: one column of cells per word (twin, intrinsic, extrinsic, 9R), pulled apart along the axis
#   m4  heptahedra: the keyed RD and TRD cut as in #126, coloured by keyed kind, pulled apart
#   m5  the Bain path: the carried keyed RD at λ = 1, 3/4, 1/2 and the bcc Voronoi cell at λ = 1/2
import os, sys, itertools
from fractions import Fraction as Fr
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from common import KIND, poly_part, line_part, frame, hepta_part, write, EDGE   # noqa: E402
from cpx import *                                                            # noqa: E402
from exact_key import faces_of, placements, tilted, fits                     # noqa: E402
from exact_hepta import pieces                                               # noqa: E402

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
C_IN, C_BTW, C_TRAP = KIND[0], KIND[1], KIND[2]          # face classes: RD in-plane rhombus, between rhombus, TRD trapezoid
MARK, DOT, AX = '#7a2e22', '#1d1a16', '#5f6f86'
ok = True


def cart(p, t=Fr(1)):
    """(u, v, k) -> render coordinates, stacking axis up (render y)."""
    x = float(p[0]) + float(p[1]) / 2; y = float(p[1]) * 3 ** .5 / 2; z = float(p[2]) * (2 / 3 * float(t)) ** .5
    return np.array([x, z, -y])


def keyed_cell_parts(kind, t, key, M=None, T=(0, 0, 0), alpha=1.0, shift=None):
    """A keyed cell as mesh parts. M, T: a placement (coordinates); key 'PD' (ideal) or 'D' (tuned)."""
    _, FS = faces_of(kind, G(t)); parts = []; sh = np.zeros(3) if shift is None else np.asarray(shift, float)
    place = (lambda x: add(mat_vec(M, x), T)) if M is not None else (lambda x: x)
    for fc in FS:
        f = [place(x) for x in fc['f']]; P = np.array([cart(x, t) for x in f]) + sh
        col = C_IN if fc['cls'] == 'RDin' else (C_BTW if fc['cls'] == 'btw' else C_TRAP)
        part = poly_part(P, [list(range(len(f)))], col, alpha, rad=0.0035)
        if 'dot' in fc and 'D' in key:            # dot: a ball just inside the pole corner, on the face
            c = P.mean(0); q = P[fc['dot']] + 0.24 * (c - P[fc['dot']])
            parts.append({'v': [np.round(q, 6).tolist()], 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': 0.022, 'balls': [[0, DOT]]})
        parts.append(part)
        if fc['cls'] == 'RDin' and 'P' in key:
            for e in fc['edges']:
                i, j = sorted(e); parts.append(line_part(P[i], P[j], MARK, rad=0.0085))
    return parts


def axis_part(c, t, col=AX, L=0.95, M=None):
    d = np.array([0, 0, 1]) if M is None else np.array([float(x) for x in mat_vec(M, EZ)])
    a = cart(tuple(Fr(0) for _ in range(3)), t); e = cart(tuple(Fr(x).limit_denominator(10 ** 6) for x in d), t)
    u = (e - a) / np.linalg.norm(e - a); c = np.asarray(c, float)
    return line_part(c - L * u, c + L * u, col, rad=0.009)


def scene(parts, dirv=(0.60, 0.52, 0.62), pad=1.10):
    P = np.vstack([np.array(p['v']) for p in parts if p['v']]); E, d = frame(P - P.mean(0) * 0, dirv, pad)
    return {'E': E, 'dir': d, 'parts': parts}


def centred(parts):
    P = np.vstack([np.array(p['v']) for p in parts if p['v']]); c = (P.max(0) + P.min(0)) / 2
    for p in parts: p['v'] = (np.array(p['v']) - c).round(6).tolist()
    return parts


# ---------- m1: the keyed cells
S = []
for kind, t, key in (('RD', Fr(1), 'PD'), ('TRD', Fr(1), 'PD'), ('RD', Fr(25, 16), 'D'), ('TRD', Fr(25, 16), 'D')):
    parts = keyed_cell_parts(kind, t, key) + [axis_part((0, 0, 0), t)]
    S.append(scene(centred(parts)))
write(os.path.join(OUT, 'm1.html'), S)

# ---------- m2: placements on one face (ideal ratio)
g = G(); _, RDF = faces_of('RD', g); _, TRF = faces_of('TRD', g)
fa_b = next(f for f in RDF if f['cls'] == 'btw' and f['w'][2] == 1)          # an upper between face of A (RD)
fb_b = next(f for f in RDF if f['cls'] == 'btw' and f['w'][2] == -1)
pl = placements([fa_b], [fb_b], g); real_b = [p for p in pl if not tilted(p)]; tilt_b = [p for p in pl if tilted(p)]
fa_i = next(f for f in RDF if f['cls'] == 'RDin'); fb_i = next(f for f in RDF if f['cls'] == 'RDin' and f['w'] == mul(-1, fa_i['w']))
pli = placements([fa_i], [fb_i], g); real_i = [p for p in pli if not tilted(p)]; tilt_i = [p for p in pli if tilted(p)]
ok &= len(real_b) == 2 and len(tilt_b) == 2 and len(real_i) == 2 and len(tilt_i) == 2
ok &= all(fits(p, ('P', 'D')) for p in real_b + real_i) and not any(fits(p, ('P', 'D')) for p in tilt_b + tilt_i)
print('m2: between face 2 real + 2 tilted; in-plane RD face 2 real + 2 tilted; the key P + D keeps exactly the real ones:', ok)
S = []
for p in (real_b[0], tilt_b[0], real_i[0], tilt_i[0]):
    A = keyed_cell_parts('RD', Fr(1), 'PD', alpha=0.30) + [axis_part((0, 0, 0), Fr(1))]
    B = keyed_cell_parts('RD', Fr(1), 'PD', M=p['L'], T=p['T']) + [axis_part(cart(p['T']), Fr(1), col=MARK, M=p['L'])]
    S.append(scene(centred(A + B), dirv=(0.66, 0.42, 0.62)))
write(os.path.join(OUT, 'm2.html'), S)

# ---------- m3: words built (one column of cells along the axis, consecutive cells over the A, B, C positions)
def column(seq, gapz=0.45):
    parts = []
    for i in range(1, len(seq) - 1):
        prev, own, nxt = seq[i - 1], seq[i], seq[i + 1]; C, F = cell(neighbours(prev, own, nxt))
        o = POS[own] + (Fr(i),); shift = cart(o) + np.array([0, i * gapz, 0])
        col = KIND[3] if letter(prev, nxt) == 'h' else KIND[1]
        for w, f in F:
            P = np.array([cart(x) for x in f]) + shift; parts.append(poly_part(P, [list(range(len(f)))], col, 1.0, rad=0.004))
    return parts
WORDS = [('ABCABACBA', 'twin'), ('ABCABABCAB', 'intrinsic'), ('ABCABACABC', 'extrinsic'), ('ABCBCACABAB', '9R')]
S = [scene(centred(column(s)), dirv=(0.80, 0.18, 0.57), pad=1.04) for s, _ in WORDS]
WANT = {'twin': 'ccchccc', 'intrinsic': 'ccchhccc', 'extrinsic': 'ccchchcc', '9R': 'chhchhchh'}
for s_, nm in WORDS:
    w = ''.join(letter(s_[i - 1], s_[i + 1]) for i in range(1, len(s_) - 1)); ok &= w == WANT[nm]; print('m3', nm, s_, w)
write(os.path.join(OUT, 'm3.html'), S)

# ---------- m4: heptahedra of the keyed cells, coloured by keyed kind, pulled apart from the centre
def hepta_scene(kind, t, keyP):
    g = G(t); _, FS = faces_of(kind, g); parts = []; keys = []
    for fc in FS:
        f = fc['f']; S_ = mul(Fr(1, len(f)), tuple(sum(x[i] for x in f) for i in range(3)))
        for k in range(len(f)):
            a, b = f[k], f[(k + 1) % len(f)]
            from exact_hepta import gram_key
            cm = tuple(sorted(['dot' if fc.get('dot') == j else 'bare' for j in (k, (k + 1) % len(f))]))
            edge = fc['cls'] == 'RDin' and frozenset((k, (k + 1) % len(f))) in fc['edges']
            keys.append(((gram_key((0, 0, 0), S_, a, b, g), fc['cls'], cm, edge if keyP else None), (S_, a, b)))
    order = sorted({k for k, _ in keys}); n = len(order)
    for k, (S_, a, b) in keys:
        tet = [cart((0, 0, 0), t), cart(S_, t), cart(a, t), cart(b, t)]
        push = 0.38 * (tet[1] - tet[0])
        parts.append(hepta_part(tet, KIND[(order.index(k) + 4) % len(KIND)], shift=push, shrink=0.94, rad=0.0025))
    return parts, n
S = []; counts = []
for kind, t, keyP in (('RD', Fr(1), True), ('TRD', Fr(1), True), ('RD', Fr(25, 16), False), ('TRD', Fr(25, 16), False)):
    parts, n = hepta_scene(kind, t, keyP); counts.append(n); S.append(scene(centred(parts), dirv=(0.62, 0.35, 0.70), pad=1.04))
print('m4 keyed kinds per panel:', counts); ok &= counts[:2] == [4, 5] and counts[2:] == [4, 5]
write(os.path.join(OUT, 'm4.html'), S)

# ---------- m5: the Bain path
def rd_cubic():
    V = sorted(set([tuple(s * e for e in p) for p in itertools.permutations((1, 0, 0)) for s in (1, -1)]) | set(itertools.product((-.5, .5), repeat=3)))
    nn = [v for v in itertools.product((-1, 0, 1), repeat=3) if sorted(map(abs, v)) == [0, 1, 1]]
    F = []
    for n in nn:
        on = [p for p in V if abs(np.dot(p, n) - 1) < 1e-9]; c = np.mean(on, 0); u = np.array(on[0]) - c; w = np.cross(n, u)
        on.sort(key=lambda p: np.arctan2(np.dot(np.array(p) - c, w), np.dot(np.array(p) - c, u))); F.append((n, on))
    return F
def bain_render(P, lam):
    P = np.atleast_2d(np.array(P, float)) * np.array([1, 1, lam ** .5])
    # stacking axis [111] (scaled by the map) drawn up: rotate so that the image of (1,1,1) points along render y
    a = np.array([1, 1, lam ** .5]); a /= np.linalg.norm(a); y = np.array([0, 1, 0.]); v = np.cross(a, y); s = np.linalg.norm(v); c = a @ y
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); R = np.eye(3) + K + K @ K * ((1 - c) / s ** 2)
    return P @ R.T
S = []; F = rd_cubic(); ax = np.array([1, 1, 1.])
for lam in (1.0, 0.75, 0.5):
    parts = []
    for n, on in F:
        perp = abs(np.dot(n, ax)) < 1e-9; col = C_IN if perp else C_BTW
        reach2 = n[0] ** 2 + n[1] ** 2 + 0.5 * n[2] ** 2
        P = bain_render(on, lam); parts.append(poly_part(P, [list(range(len(on)))], col, 1.0, rad=0.0035))
        for i in range(len(on)):                      # the key carried along: edges parallel to the axis marked, dots at the apex corners
            dv = np.array(on[(i + 1) % len(on)]) - np.array(on[i])
            if perp and np.linalg.norm(np.cross(dv, ax)) < 1e-9: parts.append(line_part(P[i], P[(i + 1) % len(on)], MARK, rad=0.0085))
            if not perp and abs(abs(np.dot(on[i], ax)) - 1.5) < 1e-9:
                q = P[i] + 0.24 * (P.mean(0) - P[i]); parts.append({'v': [np.round(q, 6).tolist()], 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': 0.022, 'balls': [[0, DOT]]})
    nmark = sum(1 for p in parts if p['tubes'] and p['tubes'][0][2] == MARK); ndot = sum(1 for p in parts if p['balls'])
    ok &= nmark == 12 and ndot == 6       # 6 axis-parallel edges, each drawn on its 2 in-plane faces; 3 + 3 between faces dotted
    S.append(scene(centred(parts), dirv=(0.35, 0.55, 0.76)))
# the bcc Voronoi cell (truncated octahedron) at λ = 1/2 in the same frame
TOv = [p for p in itertools.product((0, .5, 1, -.5, -1), repeat=3)]
cand = [v for v in itertools.product(range(-2, 3), repeat=3) if sum(v) % 2 == 0 and v != (0, 0, 0) and v[0] ** 2 + v[1] ** 2 + .5 * v[2] ** 2 <= 2]
from scipy.spatial import HalfspaceIntersection, ConvexHull
Nn = np.array([[v[0], v[1], .5 * v[2]] for v in cand], float); dd = np.array([v[0] ** 2 + v[1] ** 2 + .5 * v[2] ** 2 for v in cand]) / 2
Vt = HalfspaceIntersection(np.c_[Nn, -dd], np.zeros(3)).intersections
ok &= len(np.unique(np.round(Vt, 7), axis=0)) == 24
H = ConvexHull(Vt); fs = {}
for eq, s in zip(np.round(H.equations, 7), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
parts = []
for eq, idx in fs.items():
    idx = list(idx); P = Vt[idx]; c = P.mean(0); n = np.array(eq[:3]); u = P[0] - c; w = np.cross(n, u)
    o = np.argsort(np.arctan2((P - c) @ w, (P - c) @ u)); P = P[o]
    Pm = P                                         # corners in fcc coordinates (λ-metric Voronoi); bain_render applies the map
    parts.append(poly_part(bain_render(Pm, .5), [list(range(len(P)))], KIND[2] if len(P) == 6 else KIND[3], 1.0, rad=0.0035))
ok &= len(fs) == 14
S.append(scene(centred(parts), dirv=(0.35, 0.55, 0.76)))
write(os.path.join(OUT, 'm5.html'), S)
print('FINAL ok' if ok else 'FINAL FAIL')
