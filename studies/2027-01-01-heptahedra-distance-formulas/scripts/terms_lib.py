"""Corners of whole shell n in one cone as triples u (point O + sum (u_i/3)(X_i - O)); the construction of counts.py of the
29 Dec deltahedra study (#126 Theorems 7-8).  Study 2027-01-01-heptahedra-distance-formulas (DICTO; with Claude, Anthropic)."""
O10 = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)]


def comps(d):
    return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]


def shell_u_list(n):
    S = set()
    for a in comps(n):
        for o in O10:
            S.add((2 * a[0] + o[0], 2 * a[1] + o[1], 2 * a[2] + o[2]))
    if n >= 1:
        for m in comps(n - 1):
            for o in O10:
                S.add((2 * m[0] + 2 - o[0], 2 * m[1] + 2 - o[1], 2 * m[2] + 2 - o[2]))
    return sorted(S)
