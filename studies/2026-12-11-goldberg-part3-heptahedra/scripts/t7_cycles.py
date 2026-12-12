# 7-VII corner cycles (12 Dec 2026; with Claude (Anthropic)): for the two common type-7 block tilings, the boundary nodes of
# the block are joined into cycles by the pairing motions (a node goes to the node the motion carries it to). Poincare's
# condition: the block angles round each cycle add up to 2 pi (a node inside a straight side counts pi). Each node angle is a
# formal sum of the pentagon angles A..E and pi, read from one member; the sum minus 2 pi must lie in the span of the
# type-7 relations A + B + C + D + E = 3 pi, 2B + C = 2 pi, 2D + A = 2 pi (exact linear algebra), and is also checked in
# floats on the other members. Arc midpoints of half-turn arcs are fixed points of order 2 (not nodes; no condition).
import sys, numpy as np, sympy as sp
sys.argv = ['t_block.py', '7', '2']
src = open('t_block.py').read(); exec(src[:src.index("if __name__ == '__main__':")])
ts = np.linspace(1.7, 3.0, 40)
members = [m for m in (member(7, t) for t in ts) if m is not None]
members = members[:: max(1, len(members) // 5)][:5]
WANT = [((0, 0, 1, False),), ((0, 0, 2, False),)]
SA, SB, SC, SD, SE, PI = sp.symbols('A B C D E pi')
SYM = [SA, SB, SC, SD, SE]
REL = sp.Matrix([[1, 1, 1, 1, 1, -3], [1, 0, 0, 2, 0, -2], [0, 2, 1, 0, 0, -2]])   # rows: coefficients of A..E, pi (= 0)


def in_span(vec):
    M = REL.T; sol = sp.Matrix.hstack(M, sp.Matrix(vec)).rank() == M.rank()
    return sol


def cycles_for(P, ang, how, gens, pieces):
    lens = sorted({round(float(np.linalg.norm(P[(i + 1) % 5] - P[i])), 9) for i in range(5)})
    Bd = boundary(pieces); keep, Ltot, point, corner_pos = nodes(Bd, lens)
    pts = [point(x) for x in keep]
    # formal angle at each node
    forms = []
    for X in pts:
        f = 0; num = 0.0
        for Y in pieces:
            for i, y in enumerate(Y):
                if np.linalg.norm(X - y) < 1e-6: f += SYM[i]; num += ang[i]
            for i in range(5):
                u, v = Y[i], Y[(i + 1) % 5]; L = np.linalg.norm(v - u); t = np.dot(X - u, v - u) / L ** 2
                if 1e-6 < t * L < L - 1e-6 and abs((v - u)[0] * (X - u)[1] - (v - u)[1] * (X - u)[0]) / L < 1e-6: f += PI; num += np.pi
        forms.append((f, num))
    # union-find by the pairing motions (and inverses)
    par = list(range(len(pts)))
    def find(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for g in gens:
        for i, X in enumerate(pts):
            Y = apply(g, X[None])[0]
            for j, Z in enumerate(pts):
                if np.linalg.norm(Y - Z) < 1e-6: par[find(i)] = find(j)
    cyc = {}
    for i in range(len(pts)): cyc.setdefault(find(i), []).append(i)
    return [(sum(forms[i][0] for i in v), sum(forms[i][1] for i in v), len(v)) for v in cyc.values()]


allok = True
for K in WANT:
    print('== block', K)
    for mi, (P, ang) in enumerate(members[:3]):
        lens = sorted({round(float(np.linalg.norm(P[(i + 1) % 5] - P[i])), 9) for i in range(5)})
        got = None
        for how, pieces in blocks(P, 2):
            if how != K: continue
            Bd = boundary(pieces)
            for gens, desc in pairings(Bd, lens, pieces):
                if grow(pieces, gens, 6.0) == 'tiles' and (how, signature(pieces, gens)) and got is None:
                    got = cycles_for(P, ang, how, gens, pieces)
        if got is None: print('  member', mi, 'no tiling for this block'); allok = False; continue
        for f, num, n in got:
            vec = [sp.expand(f).coeff(x) for x in SYM] + [sp.expand(f).coeff(PI) - 2]
            ex = in_span(vec); fl = abs(num - 2 * np.pi) < 1e-7
            allok = allok and ex and fl
            if mi == 0 or not (ex and fl): print(f'  member {mi}: cycle of {n} nodes: {f} = 2 pi exactly: {ex}, float {num - 2 * np.pi:+.1e}')
print('FINAL ok' if allok else 'FINAL fail')
