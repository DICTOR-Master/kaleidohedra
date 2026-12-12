# 7-VI to 7-IX pilot (12 Dec 2026, decision 2; with Claude (Anthropic)): the isohedral tilings of Goldberg's pentagon types
# 6, 7, 8, 9 (his table; sides a = EA, b = AB, c = BC, d = CD, e = DE as for 7-V). Each type is a one-parameter family:
# members solved from the conditions (closure by fsolve). For each corner configuration whose angles add up to 2 pi, every
# arrangement (cyclic order, each neighbour turned or mirrored) gives generators; accepted when the copies tile (separating
# line overlap test, disc covered) for every member tried. Float.
import sys, itertools, numpy as np
from scipy.optimize import fsolve
exec(open('t_lib.py').read())
def build(ang, L):
    hd = [0.0]
    for k in (1, 2, 3, 4): hd.append(hd[-1] + np.pi - ang[k])
    U = [np.array([np.cos(t), np.sin(t)]) for t in hd]
    P = [np.zeros(2)]
    for k in range(4): P.append(P[-1] + L[k] * U[k])
    return np.array(P), sum(L[k] * U[k] for k in range(5))
def solve(fun, x0s):
    for x0 in x0s:
        x, info, ier, msg = fsolve(fun, x0, full_output=True)
        if ier == 1 and np.max(np.abs(fun(x))) < 1e-11: return x
    return None
def member(typ, t):
    """returns (P, angles) for parameter t, or None"""
    if typ == 6:      # A + B + D = 2pi, A = 2C (so C + E = pi); a = b = e = 1, c = d
        C = t; A = 2 * C; E = np.pi - C
        def f(x):
            B, c = x; D = 2 * np.pi - A - B; ang = [A, B, C, D, E]; L = [1, c, c, 1, 1]; return build(ang, L)[1]
        x = solve(f, [(b, c) for b in (1.5, 2.0, 2.5) for c in (0.5, 1.0, 1.5)])
        if x is None: return None
        B, c = x; ang = [A, B, C, 2 * np.pi - A - B, E]; L = [1, c, c, 1, 1]
    elif typ == 7:    # 2B + C = 2D + A = 2pi; a = b = c = d = 1
        B = t
        def f(x):
            D, e = x; C = 2 * np.pi - 2 * B; A = 2 * np.pi - 2 * D; E = B + D - np.pi; return build([A, B, C, D, E], [1, 1, 1, e, 1])[1]
        x = solve(f, [(d, e) for d in (1.5, 2.0, 2.5) for e in (0.5, 1.0, 1.5, 2.0)])
        if x is None: return None
        D, e = x; ang = [2 * np.pi - 2 * D, B, 2 * np.pi - 2 * B, D, B + D - np.pi]; L = [1, 1, 1, e, 1]
    elif typ == 8:    # 2A + B = 2D + C = 2pi; a = b = c = d = 1
        A = t
        def f(x):
            D, e = x; B = 2 * np.pi - 2 * A; C = 2 * np.pi - 2 * D; E = A + D - np.pi; return build([A, B, C, D, E], [1, 1, 1, e, 1])[1]
        x = solve(f, [(d, e) for d in (1.5, 2.0, 2.5) for e in (0.5, 1.0, 1.5, 2.0)])
        if x is None: return None
        D, e = x; ang = [A, 2 * np.pi - 2 * A, 2 * np.pi - 2 * D, D, A + D - np.pi]; L = [1, 1, 1, e, 1]
    elif typ == 9:    # E = pi/2, A = pi - D, B = (pi + D)/2, C = pi - D/2; e = a = d + b  (EA = DE = 1, AB = b, CD = 1 - b)
        D = t; ang = [np.pi - D, (np.pi + D) / 2, np.pi - D / 2, D, np.pi / 2]
        def f(x):
            b, c = x; return build(ang, [b, c, 1 - b, 1, 1])[1]
        x = solve(f, [(b, c) for b in (0.2, 0.4, 0.6) for c in (0.5, 1.0, 1.5)])
        if x is None: return None
        b, c = x; L = [b, c, 1 - b, 1, 1]
    P, cl = build(ang, L)
    if min(L) <= 1e-3 or max(ang) >= np.pi - 1e-3 or min(ang) <= 1e-3 or np.max(np.abs(cl)) > 1e-9: return None
    cr = [(P[(i + 1) % 5] - P[i])[0] * (P[(i + 2) % 5] - P[(i + 1) % 5])[1] - (P[(i + 1) % 5] - P[i])[1] * (P[(i + 2) % 5] - P[(i + 1) % 5])[0] for i in range(5)]
    if min(cr) <= 1e-6: return None
    return P, ang
CONFIGS = {6: [('A', 'B', 'D')], 7: [('B', 'B', 'C'), ('D', 'D', 'A')], 8: [('A', 'A', 'B'), ('D', 'D', 'C')], 9: [('C', 'C', 'D'), ('A', 'B', 'B')]}
IDX = {c: i for i, c in enumerate('ABCDE')}
def arrangements(cfg):
    """X = P with corner cfg[0], unmirrored, first; the others in every order, each turned or mirrored"""
    out = set()
    for perm in set(itertools.permutations(cfg[1:])):
        for mir in itertools.product((False, True), repeat=len(cfg) - 1):
            out.add(((cfg[0],) + perm, (False,) + mir))
    return sorted(out)
def gens_from(P, ang, order, mirs):
    th = 0.0; maps = []
    for cn, mr in zip(order, mirs):
        maps.append(corner_map(P, IDX[cn], th, mr)); th += ang[IDX[cn]]
    if abs(th - 2 * np.pi) > 1e-7: return None
    gXi = inv(maps[0]); g = []
    for m in maps[1:]: h = compose(gXi, m); g += [h, inv(h)]
    return g
typ = int(sys.argv[1])
ts = {6: np.linspace(0.55, 1.5, 40), 7: np.linspace(1.7, 3.0, 40), 8: np.linspace(1.6, 3.0, 40), 9: np.linspace(0.3, 2.8, 40)}[typ]
members = [m for m in (member(typ, t) for t in ts) if m is not None]
members = members[:: max(1, len(members) // 6)][:6]
print(f'type {typ}: members found {len(members)}; angles of the first {np.round(np.degrees(members[0][1]), 1) if members else None}')
# every corner multiset of size 3 or 4 whose angles add up to 2 pi for EVERY member
cfgs = []
for n in (3, 4):
    for ms in itertools.combinations_with_replacement('ABCDE', n):
        if all(abs(sum(ang[IDX[c]] for c in ms) - 2 * np.pi) < 1e-7 for P, ang in members): cfgs.append(ms)
print('  corner sets summing to 2 pi for all members:', cfgs)
results = {}
def arr_all(cfg):
    out = []
    for first in sorted(set(cfg)):
        rest = list(cfg); rest.remove(first)
        for a in arrangements(tuple([first] + rest)): out.append(a)
    return sorted(set(out))
ARR = {c: arr_all(c) for c in cfgs}
for c in cfgs:
    for (order, mirs) in ARR[c]:
        ok = sum(1 for P, ang in members if (lambda g: g is not None and test_gens(P, g, 6.0) == 'tiles')(gens_from(P, ang, order, mirs)))
        if ok: results[(order, mirs)] = ok
if not any(v == len(members) for v in results.values()):
    for c1, c2 in itertools.combinations_with_replacement(cfgs, 2):
        for a1 in ARR[c1]:
            for a2 in ARR[c2]:
                if a1 == a2: continue
                ok = 0
                for P, ang in members[:2]:
                    g1 = gens_from(P, ang, *a1); g2 = gens_from(P, ang, *a2)
                    if g1 is None or g2 is None: break
                    if test_gens(P, g1 + g2, 5.0) != 'tiles': break
                    ok += 1
                if ok == 2:
                    ok = sum(1 for P, ang in members if test_gens(P, gens_from(P, ang, *a1) + gens_from(P, ang, *a2), 6.0) == 'tiles')
                    results[(a1, a2)] = ok
for k, v in sorted(results.items(), key=lambda kv: -kv[1])[:4]: print('  ', k, v, 'of', len(members))
print('FINAL ok' if results and max(results.values()) == len(members) else 'FINAL none')
