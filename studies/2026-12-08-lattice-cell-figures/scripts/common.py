# DICTO · dictospheres.com — shared pieces for the lattice-cell figures (DICTO 8 Dec 2026: "every lattice cell needs several more
# figures"). With Claude (Anthropic).
# The #126 cut of a cone tetrahedron (O, A, B, C), corner O kept; the kind test (Gram matrix of the three edge vectors from O up to a
# simultaneous permutation: congruence fixing O, mirror images together); the label palette; mesh helpers for render3d.py.
import itertools, os, sys
from fractions import Fraction
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); STUDIES = os.path.join(HERE, '..', '..')
REN = os.path.join(STUDIES, '2026-12-04-ekp-vacuus', 'renders', 'scripts'); sys.path.insert(0, REN)
from render3d import write  # noqa: E402  (the house three.js renderer, unchanged)

EDGE = '#2b261e'
# neutral label palette: the house five (scutoid stand-in compose.py, EKP fifteen rectangles) extended to eighteen muted tones
KIND = ['#d6b46a', '#7f93a8', '#c99e95', '#9c7448', '#8f8a80', '#6f9a8d', '#a87ca0', '#c8c39a', '#5f6f86',
        '#b8604f', '#e3d3b8', '#6b5b4b', '#9fb7c4', '#d08a5c', '#7a6a8e', '#b0a48a', '#4f7a72', '#e0b8c0']


def hepta(O, A, B, C):
    """The #126 heptahedron of the tetrahedron (O, A, B, C), corners A, B, C cut at a third: 10 corners, 7 faces (outward)."""
    O, A, B, C = (np.asarray(x, float) for x in (O, A, B, C))
    t = lambda P, Q: P + (Q - P) / 3
    V = np.array([O, t(A, O), t(B, O), t(C, O), t(A, B), t(B, A), t(B, C), t(C, B), t(C, A), t(A, C)])
    F = [[0, 1, 4, 5, 2], [0, 2, 6, 7, 3], [0, 3, 8, 9, 1], [4, 5, 6, 7, 8, 9], [1, 9, 4], [2, 5, 6], [3, 7, 8]]
    c = V.mean(0); out = []
    for f in F:
        n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
        out.append(f if n @ (V[f[0]] - c) > 0 else f[::-1])
    return V, out


def gram_key(O, A, B, C, nd=6):
    """Kind of the heptahedron of (O, A, B, C): Gram matrix of A-O, B-O, C-O up to simultaneous permutation. Exact if the inputs are
    Fractions or sympy numbers (nd=None), else rounded to nd decimals."""
    vs = [[a - o for a, o in zip(X, O)] for X in (A, B, C)]
    M = [[sum(x * y for x, y in zip(vs[p], vs[q])) for q in range(3)] for p in range(3)]
    if nd is not None: M = [[round(float(x), nd) + 0.0 for x in r] for r in M]
    return min(tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3)))


def gram_float(O, A, B, C):
    vs = np.array([np.asarray(X, float) - np.asarray(O, float) for X in (A, B, C)]); M = vs @ vs.T
    return np.array([[M[o[p]][o[q]] for p in range(3) for q in range(p, 3)] for o in itertools.permutations(range(3))])


def cluster_kinds(tets, tol=1e-6):
    """Float kinds by tolerance: two pieces are one kind when some ordering of one Gram matrix is within tol of the other's.
    Returns (labels, number of kinds); labels ordered by first appearance of a sorted key."""
    G = [gram_float(*t[:4]) for t in tets]; reps = []; lab = []
    for g in G:
        for k, r in enumerate(reps):
            if np.min(np.abs(g - r[0]).max(axis=1)) < tol: lab.append(k); break
        else: reps.append(g); lab.append(len(reps) - 1)
    return lab, len(reps)


def kinds_checked(tets, nd=6, tol=1e-6):
    """Kind labels by rounded keys, asserted equal to the tolerance clustering (float samples); colours by sorted key."""
    keys = [gram_key(*t[:4], nd=nd) for t in tets]; order = sorted(set(keys)); lab = [order.index(k) for k in keys]
    lab2, n2 = cluster_kinds(tets, tol)
    assert n2 == len(order), ('rounding and tolerance disagree', n2, len(order))
    assert all((lab[i] == lab[j]) == (lab2[i] == lab2[j]) for i in range(len(lab)) for j in range(i + 1, len(lab)))
    return lab, len(order)


def face_cones(F, split='foot'):
    """Cone tetrahedra (O, S, V_k, V_k+1) of a cell given as [(foot, ordered corners)] (census.py's lattice_cell format)."""
    out = []
    for foot, f in F:
        S = foot if split == 'foot' else f.mean(0)
        for k in range(len(f)): out.append((np.zeros(3), S, f[k], f[(k + 1) % len(f)], len(f)))
    return out


def hepta_part(tet, col, shift=None, shrink=1.0, alpha=1.0, rad=0.0035):
    V, F = hepta(*tet[:4]); c = V.mean(0); V = c + shrink * (V - c)
    if shift is not None: V = V + shift
    tris = [[f[0], a, b] for f in F for a, b in zip(f[1:-1], f[2:])]
    E = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))})
    return {'v': np.round(V, 6).tolist(), 't': tris, 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[int(a), int(b), EDGE, None] for a, b in E], 'rad': rad, 'balls': []}


def poly_part(V, F, col, alpha=1.0, rad=0.003, edges=True, edge_col=EDGE):
    V = np.asarray(V, float); tris = [[f[0], a, b] for f in F for a, b in zip(f[1:-1], f[2:])]
    E = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))}) if edges else []
    return {'v': np.round(V, 6).tolist(), 't': [[int(i) for i in t] for t in tris], 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[int(a), int(b), edge_col, None] for a, b in E], 'rad': rad, 'balls': []}


def cell_part(F, col='#e9dfc8', alpha=0.18, rad=0.0025):
    """A cell [(foot, corners)] as one see-through mesh."""
    P = np.unique(np.round(np.vstack([f for _, f in F]), 9), axis=0)
    idx = lambda p: int(np.argmin(np.linalg.norm(P - p, axis=1)))
    return poly_part(P, [[idx(p) for p in f] for _, f in F], col, alpha, rad)


def line_part(a, b, col, rad=0.004):
    return {'v': [list(map(float, a)), list(map(float, b))], 't': [], 'c': [], 'a': 1.0, 'tubes': [[0, 1, col, '#efe6d2']], 'rad': rad, 'balls': []}


def frame(P, dirv, pad=1.08):
    d = np.asarray(dirv, float); d /= np.linalg.norm(d); x = np.cross([0, 1, 0], d); x /= np.linalg.norm(x); y = np.cross(d, x)
    P = np.asarray(P, float); return float(max(np.abs(P @ x).max(), np.abs(P @ y).max()) * pad), d.tolist()


def census_env():
    """census.py's lattices, cell routine and samples (run in its folder, as make_cells.py does)."""
    here = os.getcwd(); os.chdir(os.path.join(STUDIES, '2026-12-07-parallelohedra-map', 'scripts'))
    g = {}; src = open('census.py').read(); exec(src.split('res = {}')[0], g); os.chdir(here); return g


def pca_dir(P, w=(0.75, 0.55, 0.35)):
    """A view for a flattened object: mostly along its thinnest axis, tilted toward the middle and longest axes; y kept up."""
    P = np.asarray(P, float); P = P - P.mean(0); _, _, Vt = np.linalg.svd(P, full_matrices=False)
    d = w[0] * Vt[2] + w[1] * Vt[1] + w[2] * Vt[0]; d /= np.linalg.norm(d); return (-d if d[1] < 0 else d).tolist()
