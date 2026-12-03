# Silence (Tacitus) and sonar scans of the two stars (DICTO 3 Dec: "can they be scanned for silence etc by spherical waves, and
# sonar"). With Claude (Anthropic).
# SILENCE (Tacitus, working definition of 25 Nov: a set of directions, weighted, is silent in degree l when every spherical
# harmonic of degree l averages to zero over it). Three weighted direction sets per star, degrees 1..12, 50-digit arithmetic
# (mpmath), power P_l = sum_m |sum_i w_i Y_lm(d_i)|^2 / (sum w_i)^2; silent when P_l < 1e-40:
#   faces: the 48 outer triangles' outward normals, weighted by area; tips: the 12 neighbour/3 corners; dents: the 14
#   Voronoi-vertex/3 corners (both unweighted).
# SONAR: a ping from the atom in every direction; echo = distance to the star's surface along the ray (one echo per ray: the
# star is star-shaped about the atom). Echo map on a 1 deg grid (equirectangular PNG), echo range, and the echo map's own
# spherical-wave spectrum (degree power of r(direction), Fibonacci-sphere quadrature, 200k points: numerical).
# Controls: POSITIVE the cube's face normals are silent in degree 2 (and odd degrees) and loud in degree 4 (classical);
# POSITIVE the lower-hemisphere echoes of c and h agree (their lower halves are equal).
import sys, json
from math import sqrt
import numpy as np, mpmath as mp
_argv = sys.argv; sys.argv = [sys.argv[0]]
src = open('to_turn.py').read(); exec(src[:src.index('WORDS = ')]); sys.argv = _argv
mp.mp.dps = 50
S3, S23 = mp.sqrt(3), mp.sqrt(mp.mpf(2) / 3)
def cartm(p): return [mp.mpf(p[0].numerator) / p[0].denominator / 3 + mp.mpf(p[1].numerator) / p[1].denominator / 6,
                      mp.mpf(p[1].numerator) / p[1].denominator / 3 * S3 / 2, mp.mpf(p[2].numerator) / p[2].denominator * S23]
def star(word):
    P = positions(word); S = atoms_of(P); C = cells(S); k = len(P) // 2
    ou, ov = OFF[P[k]]; X = (ou, ov, k); tris = []; tips = set(); dents = set()
    for kind, V in C:
        if X not in V: continue
        Z = centre(V); dents.add(tuple(Fr(Z[i] - X[i]) / 3 for i in range(3)))
        for f in faces(kind, V):
            if X not in f: continue
            a, b = [q for q in f if q != X]
            tris.append([tuple(Fr(y[i] - X[i]) / 3 for i in range(3)) for y in (Z, a, b)])
            for y in (a, b): tips.add(tuple(Fr(y[i] - X[i]) / 3 for i in range(3)))
    return [[cartm(p) for p in t] for t in tris], [cartm(p) for p in tips], [cartm(p) for p in dents]
def sub(a, b): return [x - y for x, y in zip(a, b)]
def crs(a, b): return [a[1]*b[2] - a[2]*b[1], a[2]*b[0] - a[0]*b[2], a[0]*b[1] - a[1]*b[0]]
def dt(a, b): return sum(x*y for x, y in zip(a, b))
def power(dirs, w, L):
    out = []
    for l in range(1, L + 1):
        tot = mp.mpf(0)
        for m in range(-l, l + 1):
            s = mp.mpc(0)
            for d, wi in zip(dirs, w):
                r = mp.sqrt(dt(d, d)); th = mp.acos(d[2] / r); ph = mp.atan2(d[1], d[0])
                s += wi * mp.spherharm(l, m, th, ph)
            tot += abs(s) ** 2
        out.append(tot / sum(w) ** 2)
    return out
res = {}; OK = True; L = 12
cube = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]
pc = power([[mp.mpf(x) for x in d] for d in cube], [1] * 6, 4)
pos1 = pc[1] < 1e-40 and pc[0] < 1e-40 and pc[2] < 1e-40 and pc[3] > 1e-3
print(f"CONTROL cube face normals: silent degrees {[l + 1 for l, p in enumerate(pc) if p < 1e-40]}, loud degree 4: {pc[3] > 1e-3} -> {pos1}")
OK &= pos1
geo = {}
for name, w in (('c', 'ccccc'), ('h', 'hhhhh')):
    tris, tips, dents = star(w); geo[name] = tris
    nrm, area = [], []
    for A, B, C in tris:
        n = crs(sub(B, A), sub(C, A)); a = mp.sqrt(dt(n, n)) / 2
        cen = [(A[i] + B[i] + C[i]) / 3 for i in range(3)]
        if dt(n, cen) < 0: n = [-x for x in n]
        nrm.append(n); area.append(a)
    r = {}
    for lab, D, W in (('faces (area-weighted normals)', nrm, area), ('tips (12)', tips, [1] * len(tips)), ('dents (14)', dents, [1] * len(dents))):
        p = power(D, W, L)
        r[lab] = {'silent_degrees': [l + 1 for l, x in enumerate(p) if x < 1e-40], 'power': [float(x) for x in p]}
        print(f"{name} star, {lab}: silent in degrees {r[lab]['silent_degrees']}; loudest degree {1 + int(np.argmax([float(x) for x in p]))}; power l=1..{L}: {', '.join(f'{float(x):.2e}' for x in p)}", flush=True)
    res[name] = r
# SONAR (floats are enough for a picture; echo values are distances to planar faces)
def echo(tris, dirs):
    T = np.array([[[float(x) for x in p] for p in t] for t in tris])
    A, B, C = T[:, 0], T[:, 1], T[:, 2]
    e1, e2 = B - A, C - A
    best = np.full(len(dirs), np.inf)
    for i in range(len(T)):   # Moller-Trumbore, origin at the atom
        p = np.cross(dirs, e2[i]); det = p @ e1[i]
        with np.errstate(divide='ignore', invalid='ignore'):
            inv = 1 / det; s = -A[i]; u = (p @ s) * inv
            q = np.cross(s, e1[i]); v = (dirs @ q) * inv; t = (q @ e2[i]) * inv
        hit = (np.abs(det) > 1e-14) & (u >= -1e-12) & (v >= -1e-12) & (u + v <= 1 + 1e-12) & (t > 1e-12)
        best = np.where(hit & (t < best), t, best)
    return best
th = np.radians(np.arange(0.5, 180, 1.0)); ph = np.radians(np.arange(0.5, 360, 1.0))
TH, PH = np.meshgrid(th, ph, indexing='ij')
dirs = np.stack([np.sin(TH) * np.cos(PH), np.sin(TH) * np.sin(PH), np.cos(TH)], -1).reshape(-1, 3)
maps = {}
for name in ('c', 'h'):
    e = echo(geo[name], dirs); assert np.isfinite(e).all(); maps[name] = e.reshape(TH.shape)
    res[name]['sonar'] = {'echo_min': float(e.min()), 'echo_max': float(e.max()), 'one_echo_every_ray': True}
    print(f"{name} star sonar: echo from {e.min():.6f} to {e.max():.6f} (edge 1; tips at 1/3 = 0.333333)")
lower = TH > np.pi / 2
agree = np.allclose(maps['c'][lower], maps['h'][lower], atol=1e-9); diff_up = float(np.abs(maps['c'] - maps['h'])[~lower].max())
print(f"CONTROL lower-hemisphere echoes of c and h agree: {agree}; upper hemisphere largest difference {diff_up:.6f}")
OK &= agree and diff_up > 1e-3
# echo-map spectrum (numerical)
n = 200000; i = np.arange(n) + 0.5; z = 1 - 2 * i / n; phi = np.pi * (1 + 5 ** 0.5) * i
F = np.stack([np.sqrt(1 - z * z) * np.cos(phi), np.sqrt(1 - z * z) * np.sin(phi), z], -1)
from scipy.special import sph_harm_y
for name in ('c', 'h'):
    e = echo(geo[name], F); t_ = np.arccos(F[:, 2]); p_ = np.arctan2(F[:, 1], F[:, 0]); spec = []
    for l in range(0, 9):
        spec.append(float(sum(abs((sph_harm_y(l, m, t_, p_) * e).mean() * 4 * np.pi) ** 2 for m in range(-l, l + 1))))
    res[name]['sonar']['spectrum_l0_8'] = spec
    print(f"{name} echo-map spectrum l=0..8 (numerical): {', '.join(f'{x:.2e}' for x in spec)}")
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
fig, ax = plt.subplots(1, 3, figsize=(15, 3.6), constrained_layout=True)
vmin = min(m.min() for m in maps.values()); vmax = max(m.max() for m in maps.values())
for a, (lab, M_) in zip(ax, (('c star', maps['c']), ('h star', maps['h']), ('c minus h', maps['c'] - maps['h']))):
    im = a.imshow(M_, extent=[0, 360, 180, 0], aspect='auto', cmap='viridis' if 'minus' not in lab else 'RdBu', vmin=None if 'minus' in lab else vmin, vmax=None if 'minus' in lab else vmax)
    a.set_title(f"Sonar echo from the atom: {lab}"); a.set_xlabel('longitude (deg)'); a.set_ylabel('angle from the up axis (deg)'); fig.colorbar(im, ax=a)
fig.savefig('../figures/star-sonar.png', dpi=130)
json.dump(res, open('../data/silence_sonar.json', 'w'), indent=1)
print('FINAL ok' if OK else 'FINAL FAIL')
