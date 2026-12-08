# Shared helpers for the figs_v2_*.py figures of the paper "Four Cells Build Every Ice Stacking" (DICTO 8 Dec 2026: "Four cells also
# needs more figs"). With Claude (Anthropic). Imported by the figs_v2_*.py scripts; run alone it checks its own constants.
# Exact cells come from exact_ice.py (rational coordinates, Fractions); floats only for drawing.
# Colours: faces as Figure 1 (triangles beige, hexagons blue, nine-gons red); key marks as Figure 2 (h tall red, c low blue).
# PAIR colours label the four cell types (cc, hh, hc, ch) only; they carry no other meaning.
from fractions import Fraction as Fr
import numpy as np
from exact_ice import exact_cell, hl, SF, dot, sub, add, atom
FACE = {3: (0.85, 0.80, 0.68), 6: (0.55, 0.70, 0.85), 9: (0.80, 0.55, 0.55)}
KEY = {'h': (0.11, (0.85, 0.30, 0.30)), 'c': (0.055, (0.25, 0.45, 0.85))}
PAIR = {'cc': '#4f7fc4', 'hh': '#c9524f', 'hc': '#e3a03c', 'ch': '#4fa89a'}
PAIR_NAME = {'cc': 'c, c', 'hh': 'h, h', 'hc': 'h then c', 'ch': 'c then h'}
TABLE = {'cc': (16, Fr(1, 4)), 'hh': (15, Fr(1, 4)), 'hc': (16, Fr(97, 384)), 'ch': (15, Fr(95, 384))}   # Theorem 1: corners, volume / sqrt2
SIZES = {'cc': (12, 4, 0), 'hh': (7, 3, 1), 'hc': (9, 3, 1), 'ch': (10, 4, 0)}                          # triangles, hexagons, nine-gons
MARK = '  ·  DICTO'

def real(p): return np.array([float(x) for x in p]) * SF

def ctype(word, i, k): return hl(word, i) + hl(word, i + 1 if k else i - 1)

def matches_table(C, t):
    """the exact cell C has Theorem 1's corner count, face sizes and volume for type t (and passed the exact checks)."""
    s = C['sizes']
    return (C['inside'] and C['euler'] and C['deg_ok'] and C['cert'] and len(C['corners']) == TABLE[t][0] and C['vol'] == TABLE[t][1]
            and (s.count(3), s.count(6), s.count(9)) == SIZES[t] and len(s) == sum(SIZES[t]))

def word_from_letters(letters, p0='A', p1='B'):
    """positions p0 p1 p2 ... realising the letter word (letter of layer j = letters[j-1]): the paper's rule (h repeats the position
    before last, c takes the third position)."""
    P = [p0, p1]
    for x in letters:
        P.append(P[-2] if x == 'h' else ({'A', 'B', 'C'} - {P[-1], P[-2]}).pop())
    return ''.join(P)

def face_polys(C, shift=(0, 0, 0)):
    """real-coordinate face polygons of the exact cell C (corners relative to its atom), translated to the atom position + shift."""
    X = real(C['X']) + np.asarray(shift, float)
    R = np.array([real(p) for p in C['corners']]) + X
    return {q: R[f] for q, f in C['faces'].items()}

def hull_polys(P):
    """faces of the convex hull of the float points P as polygons (coplanar hull triangles merged, corners in cyclic order)."""
    from scipy.spatial import ConvexHull
    P = np.asarray(P, float); H = ConvexHull(P); P = P[H.vertices]; groups = {}     # true corners only (no points on edges)
    for eq in H.equations:
        key = tuple(np.round(eq, 7))
        if key in groups: continue
        on = np.where(np.abs(P @ eq[:3] + eq[3]) < 1e-8)[0]
        Q = np.unique(np.round(P[on], 10), axis=0); c = Q.mean(0); n = eq[:3]
        u = Q[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        groups[key] = Q[np.argsort(np.arctan2((Q - c) @ w, (Q - c) @ u))]
    return list(groups.values())

def shade(rgb, F, alpha=1.0, light=(-0.35, 0.45, 0.82)):
    """face colour lit by a fixed light: rgb scaled by 0.72 + 0.28 |n.l| (n the face normal); labels keep their hue."""
    import matplotlib.colors as mc
    F = np.asarray(F, float); n = np.cross(F[1] - F[0], F[2] - F[0])
    for s in range(2, len(F) - 1):
        if np.linalg.norm(n) > 1e-9: break
        n = np.cross(F[s] - F[0], F[s + 1] - F[0])
    n /= np.linalg.norm(n); l = np.asarray(light) / np.linalg.norm(light)
    r = np.array(mc.to_rgb(rgb)) * (0.72 + 0.28 * abs(n @ l))
    return tuple(np.clip(r, 0, 1)) + (alpha,)

def card_axes(ax, lim, centre=(0, 0, 0)):
    c = np.asarray(centre, float)
    ax.set_xlim(c[0] - lim, c[0] + lim); ax.set_ylim(c[1] - lim, c[1] + lim); ax.set_zlim(c[2] - lim, c[2] + lim)
    ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()

if __name__ == '__main__':
    w = word_from_letters('hhcchhcchhcc')
    ok = all(hl(w, j) == 'hhcchhcchhcc'[j - 1] for j in range(1, len(w) - 1)) and set(PAIR) == set(TABLE) == set(SIZES)
    print('word', w, '| letters reproduced:', ok)
    print('FINAL ok' if ok else 'FINAL FAIL')
