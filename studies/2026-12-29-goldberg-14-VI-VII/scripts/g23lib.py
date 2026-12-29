"""Goldberg 1979, 14-II and 14-III (29 Dec 2026). Exact Dirichlet regions (Fractions only), corners by g14lib.polytope.
Purpose: rebuild Goldberg's 14-II ("asymmetric truncated octahedron ... two orientations") and 14-III ("trigonal
orthotetrakaidecahedron, eight triangles and six hexagons") as Dirichlet regions of a point set with a transitive isometry group.
14-II  sites (2i, 2j, 2m) and (2i+1, 2j+1, 2m+1-s); metric x^2 + y^2 + c z^2 (c = squared height unit). s = 0: the body-centred
       tetragonal lattice (c = 1: bcc, the regular truncated octahedron 14-I). The isometry (x, y, z) -> (x+1, y+1, 1-s-z) exchanges
       the two classes (a flip: the second orientation); lattice (2,0,0), (0,2,0), (0,0,2).
14-III sites (i, j, 2m) and (i+1/3, j+1/3, 2m+1) in the triangular frame (u, v, w), metric u^2 + uv + v^2 + c w^2 (c = squared layer
       distance, triangle side 1): the hcp arrangement, c = 2/3 the close packing. The point reflection about (1/6, 1/6, 1/2)
       exchanges the classes; lattice (1,0,0), (0,1,0), (0,0,2).
With Claude (Anthropic)."""
from fractions import Fraction as Fr
from collections import Counter
from math import isqrt
import g14lib as L

def gram(kind, c):
    if kind == '14II': return ((1, 0, 0), (0, 1, 0), (0, 0, c))
    return ((1, Fr(1, 2), 0), (Fr(1, 2), 1, 0), (0, 0, c))

def q(G, a, b): return sum(a[i] * G[i][k] * b[k] for i in range(3) for k in range(3))

def sites(kind, s, R=3, Rz=None):
    out = []
    Rz = R if Rz is None else Rz
    for m in range(-Rz, Rz + 1):
        for i in range(-2 * R, 2 * R + 1):
            for j in range(-2 * R, 2 * R + 1):
                if kind == '14II':
                    out.append((Fr(2 * i), Fr(2 * j), Fr(2 * m))); out.append((Fr(2 * i + 1), Fr(2 * j + 1), Fr(2 * m + 1) - s))
                else:
                    out.append((Fr(i), Fr(j), Fr(2 * m))); out.append((Fr(i) + Fr(1, 3), Fr(j) + Fr(1, 3), Fr(2 * m + 1)))
    return [p for p in out if p != (0, 0, 0)]

def cell(kind, c, s=Fr(0), R=3, Rz=None):
    if Rz is None: Rz = max(R, isqrt(int(2 / c)) + 2)          # enough layers when the layers are close (small c)
    G = gram(kind, c); S = sites(kind, s, R, Rz)
    H = [(tuple(sum(p[i] * G[i][k] for i in range(3)) for k in range(3)), q(G, p, p) / 2, p) for p in S]
    H.sort(key=lambda h: h[1])
    Vs, tight = L.polytope(H)
    r2 = max(q(G, v, v) for v in Vs)
    # completeness: every site within 2 r of 0 is in the window (the window holds every site of norm <= that of its edge)
    SS = set(S); edge = min(q(G, p, p) for p in sites(kind, s, R + 1, Rz + 1) if p not in SS)
    assert 4 * r2 < edge, ('window too small', float(r2), float(edge))
    F = L.faces(Vs, tight)
    return Vs, F, H, tight

def describe(kind, c, s=Fr(0)):
    Vs, F, H, t = cell(kind, c, s)
    return L.row(Vs, F), L.volume(Vs, F), sorted(H[m][2] for m in F)
