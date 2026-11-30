# Shared helper (1 Dec 2026, after the Fable review, item 2; with Claude (Anthropic)): move a rhombohedron's cut corner onto its
# three-fold axis. For corner signs e_i the edges are e_i E_i with dot products e_i e_j (E_i . E_j); choose the signs so that all
# three dot products have the same sign (all acute: prolate's three-fold corner; all obtuse: oblate's). Their product is fixed, so
# such signs exist; the corner is o + sum of the E_i with e_i = -1.
import numpy as np, itertools
def axis_corner(o, E):
    E = [np.array(x, float) for x in E]; d = {(i, j): E[i] @ E[j] for i, j in ((0, 1), (0, 2), (1, 2))}
    s = np.sign(d[0, 1] * d[0, 2] * d[1, 2]) or 1.0
    e = [1.0, s * np.sign(d[0, 1]) or 1.0, s * np.sign(d[0, 2]) or 1.0]
    assert all(np.sign(e[i] * e[j] * d[i, j]) in (s, 0) for i, j in d), "no three-fold corner"
    o2 = np.array(o, float) + sum((E[i] for i in range(3) if e[i] < 0), np.zeros(3))
    return o2, [e[i] * E[i] for i in range(3)]
def kept_key(o, E):
    """shape of the half cut at corner o (kept corner first; mirror images equal): edges of T = o, o + 3/2 E_i, over the longest"""
    T = [np.array(o, float)] + [np.array(o, float) + 1.5 * np.array(x) for x in E]; best = None
    for p in itertools.permutations((1, 2, 3)):
        Q = [T[0]] + [T[i] for i in p]; ed = [np.linalg.norm(Q[i] - Q[j]) for i, j in itertools.combinations(range(4), 2)]; m = max(ed)
        k = tuple(round(x / m, 6) for x in ed); best = k if best is None or k < best else best
    return best
