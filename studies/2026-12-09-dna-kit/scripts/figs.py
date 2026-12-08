# DICTO · dictospheres.com — renders of the keyed DNA kit (DICTO's idea, 9 Dec 2026), from the marks fixed by dna_kit.py (logs/kit.json).
# House three.js renderer (2026-12-04-ekp-vacuus render3d.py) through the lattice-cell helpers (2026-12-08-lattice-cell-figures common.py).
# Scenes (renders/html/kit.html): 0 one base pair (A-T), pulled apart across the hexagon; 1 one turn (10 pairs, 36 deg each) with the two
# strands through the kept corners; 2 the pairing key, the two hexagons opened like a book about the dyad axis; 3 a pair's top face
# from above (stacking studs and sockets); 4 the next pair's bottom face from below. Neutral label palette (letters), not app colours.
# World z (the helix axis) is drawn upward: renderer (x, y, z) = (x, z, -y), a proper rotation, so the right-handed helix stays right-handed.
# With Claude (Anthropic).
import os, sys, json, math
import numpy as np
from fractions import Fraction
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from common import hepta, poly_part, line_part, frame, write, EDGE, KIND
OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
kj = json.load(open(os.path.join(HERE, '..', 'logs', 'kit.json')))
tmpl = kj['hex_template']; bumps = [np.array([float(Fraction(x)) for x in kj[k]]) for k in ('bump_a', 'bump_b')]
COL = {'A': KIND[0], 'T': KIND[1], 'G': KIND[2], 'C': KIND[5]}; comp = {'A': 'T', 'T': 'A', 'G': 'C', 'C': 'G'}
STUD, SOCK = '#efe6d2', '#1d1813'
V1, F1 = hepta([0, 0, 0], [1.5, 0, 0], [0, 1.5, 0], [0, 0, 1.5])          # the half-cube, O kept (#126)
H = [np.array(v) for v in [(1, .5, 0), (.5, 1, 0), (0, 1, .5), (0, .5, 1), (.5, 0, 1), (1, 0, .5)]]
cc = np.array([.5, .5, .5]); n = np.ones(3) / math.sqrt(3)
assert all(any(np.allclose(h, v) for v in V1) for h in H)
Rf = lambda p: cc + np.array([[0, -1, 0], [-1, 0, 0], [0, 0, -1]]) @ (np.asarray(p) - cc)
def rot(deg):
    a = math.radians(deg); return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
S = lambda k, p, deg=36: np.array([.5, .5, k]) + rot(k * deg) @ (np.asarray(p, float) - np.array([.5, .5, 0]))
socks = [np.array([.5, .5, 0]) + rot(-36) @ (b - np.array([.5, .5, 1])) for b in bumps]
def piece_marks(letter, eps=0.012):
    """marks of a piece in its own (P1) frame: (point, colour, radius)"""
    out = []
    for i, r in enumerate(tmpl):
        p = cc + 0.62 * (H[i] - cc) + eps * n
        if r == 1: out.append((p, COL[letter], 0.055))
        if r == 2: out.append((p, SOCK, 0.045))
    out += [(b + [0, 0, eps], STUD, 0.035) for b in bumps] + [(s - [0, 0, eps], SOCK, 0.03) for s in socks]
    return out
def toR(P): P = np.atleast_2d(P); return np.c_[P[:, 0], P[:, 2], -P[:, 1]]
def piece(letter, M=lambda p: p, alpha=1.0, marks=True, rad=0.004):
    V = np.array([M(v) for v in V1]); part = poly_part(toR(V), F1, COL[letter], alpha, rad)
    parts = [part]
    if marks:
        for p, col, r in piece_marks(letter):
            parts.append({'v': toR(M(p)).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': r / 1.25, 'balls': [[0, col]], '_abs': True})
    return parts
def fix(parts, E):     # the renderer scales tube/ball radii by E; absolute radii for marks
    for p in parts:
        if p.pop('_abs', False): p['rad'] = p['rad'] / E
    return parts
scenes = []
# 0: one base pair, A (strand 1) and T (its partner R(P1)), pulled apart along the hexagon normal
g = 0.18
pa = piece('A', lambda p: np.asarray(p) - g * n); pt = piece('T', lambda p: Rf(p) + g * n)
P = np.vstack([np.array(q['v']) for q in pa + pt]); c0 = P.mean(0)
for q in pa + pt: q['v'] = (np.array(q['v']) - c0).round(6).tolist()
E, d = frame(np.vstack([np.array(q['v']) for q in pa + pt]), [1.0, 0.55, 1.25], 1.12); scenes.append({'E': E, 'dir': d, 'parts': fix(pa + pt, E)})
# 1: one turn, sequence on strand 1, partners on strand 2; strands through the kept corners O_k and O'_k
seq = 'ATGCGTACCA'; parts = []
for k, L in enumerate(seq):
    parts += piece(L, lambda p, k=k: S(k, p), marks=False, rad=0.0025) + piece(comp[L], lambda p, k=k: S(k, Rf(p)), marks=False, rad=0.0025)
s1 = [S(k, [0, 0, 0]) for k in range(10)]; s2 = [S(k, [1, 1, 1]) for k in range(10)]
toH = lambda P: np.atleast_2d(P)[:, [2, 0, 1]]                            # the turn lies on its side: world (x, y, z) -> (z, x, y), proper
for q in parts: q['v'] = toH(np.c_[np.array(q['v'])[:, 0], -np.array(q['v'])[:, 2], np.array(q['v'])[:, 1]]).tolist()
for st in (s1, s2):
    for a_, b_ in zip(st[:-1], st[1:]):
        lp = line_part(toH(a_)[0], toH(b_)[0], '#efe6d2', 0.0035); lp['tubes'][0][3] = '#3a3226'; parts.append(lp)
    parts.append({'v': toH(np.array(st)).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': 0.0045, 'balls': [[i, '#efe6d2'] for i in range(10)]})
P = np.vstack([np.array(q['v']) for q in parts]); c0 = P.mean(0)
for q in parts: q['v'] = (np.array(q['v']) - c0).round(6).tolist()
E, d = frame(np.vstack([np.array(q['v']) for q in parts]), [0.12, 0.42, 1.0], 1.03); scenes.append({'E': E, 'dir': d, 'parts': fix(parts, E)})
# 2: the pairing key: A and its partner T opened like a book about the dyad axis (direction (1,-1,0) in the hexagon), hexagons to the viewer
e = np.array([1, 1, -2]) / math.sqrt(6); sh = 1.35
pa = piece('A', lambda p: np.asarray(p) - 0.5 * sh * e); pt = piece('T', lambda p: np.asarray(p) + 0.5 * sh * e)
P = np.vstack([np.array(q['v']) for q in pa + pt]); c0 = P.mean(0)
for q in pa + pt: q['v'] = (np.array(q['v']) - c0).round(6).tolist()
dv = toR(n)[0] + 0.02 * toR(np.array([1, -1, 0]))[0]
E, d = frame(np.vstack([np.array(q['v']) for q in pa + pt]), dv, 1.12); scenes.append({'E': E, 'dir': d, 'parts': fix(pa + pt, E)})
# 3, 4: stacking: a pair's top seen from above; the next pair's bottom seen from below (in its place over the first: turned 36 deg)
for k, view in ((0, [0.02, 1, 0.05]), (1, [0.02, -1, 0.05])):
    pp = piece('G', lambda p, k=k: S(k, p)) + piece('C', lambda p, k=k: S(k, Rf(p)))
    ax = line_part(toR(np.array([.5, .5, k - 0.35]))[0], toR(np.array([.5, .5, k + 1.35]))[0], '#3a3226', 0.004)
    pp = [q for q in pp] + [ax]
    for q in pp: q['v'] = (np.array(q['v']) - toR(np.array([.5, .5, k + .5]))[0]).round(6).tolist()
    E, d = frame(np.vstack([np.array(q['v']) for q in pp]), view, 1.12); scenes.append({'E': E, 'dir': d, 'parts': fix(pp, E)})
write(os.path.join(OUT, 'kit.html'), scenes)
ok = len(scenes) == 5 and len(V1) == 10 and len(F1) == 7
print('scenes', len(scenes)); print('FINAL ok' if ok else 'FINAL FAIL')
