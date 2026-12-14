"""Inclined prisms, full test (15 Dec 2026, DICTO "keep going on part 3"; with Claude (Anthropic)); float survey.
Column construction (Proposition 3, Goldberg 1974): the inclined prism over P fills space if a squeeze M P (M = R(-phi) diag(1, lam)
R(phi), 0 < lam < 1, lam = cos of the tilt) tiles the plane. The 13 Dec survey tested only type 2 and each member's own type. Here every
squeeze is tested against all fifteen types of convex pentagons that tile (conditions as listed on Wikipedia, Pentagonal tiling,
fetched 15 Dec 2026; types 1-5 Reinhardt 1918, 6-8 Kershner 1968, 10 James 1975, 9 and 11-13 Rice 1976-77, 14 Stein 1985,
15 Mann-McLoud-Von Derau 2015; the list complete by Rao 2017, computer-assisted), under all 10 labellings.
Members: Goldberg's types 2-9 (James's pentagon = his 9 = Wikipedia type 10), as incl_pilot.py. Type 1 (two parallel sides) is
affine-invariant and is reported per member, not searched. Usage: incl_all15.py TYPES N STARTS (e.g. 23456789 2 4 = pilot).
Prints per member the hits (target type, phi, lam); FINAL ok only if the controls pass: every member is found again as its own
Wikipedia type at lam = 1, and a type-2 member finds its glide-axis squeezes as type 2."""
import sys, numpy as np, itertools, time
from scipy.optimize import least_squares
sys.argv += [] ; exec(open(__file__.replace('incl_all15.py', 'incl_pilot.py')).read().split('t0 = time.time()')[0])  # angs, sides, res, pent, ok, member, labellings, M
d2 = np.radians
def wres(t, P):
    """Wikipedia conditions; sides a..e clockwise from corners A..E. Our pentagons run counterclockwise, so in our labelling
    side a (from A, clockwise) = A->E, b = B->A, c = C->B, d = D->C, e = E->D: as sides() returns (EA, AB, BC, CD, DE)."""
    A, B, C, D, E = angs(P); a, b, c, d, e = sides(P); pi = np.pi
    return {1: [B + C - pi],
            2: [c - e, B + D - pi],
            3: [a - b, d - c - e, A - 2*pi/3, C - 2*pi/3, D - 2*pi/3],
            4: [b - c, d - e, B - pi/2, D - pi/2],
            5: [a - b, d - e, A - pi/3, D - 2*pi/3],
            6: [a - d, a - e, b - c, B + D - pi, 2*B - E],
            7: [b - c, b - d, b - e, B + 2*E - 2*pi, 2*C + D - 2*pi],
            8: [b - c, b - d, b - e, 2*B + C - 2*pi, D + 2*E - 2*pi],
            9: [b - c, b - d, b - e, 2*A + C - 2*pi, D + 2*E - 2*pi],
            10: [a - b, a - c - e, A - pi/2, B + E - pi, B + 2*C - 2*pi],
            11: [2*a + c - d, d - e, A - pi/2, C + E - pi, 2*B + C - 2*pi],
            12: [2*a - d, d - c - e, A - pi/2, C + E - pi, 2*B + C - 2*pi],
            13: [d - 2*a, a - e, B - pi/2, E - pi/2, 2*A + D - 2*pi],
            14: [2*a - 2*c, 2*a - d, d - e, A - pi/2, 2*B + C - 2*pi, C + E - pi],
            15: [a - c, a - e, b - 2*a, A - d2(150), B - d2(60), C - d2(135), D - d2(105), E - d2(90)]}[t]
GOLD2WIKI = {2: None, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 10}   # own type in Wikipedia's numbering (2: checked separately)
def hits(P, t, starts):
    out = []
    for lab in range(10):                                # the unsqueezed pentagon itself (lam = 1): a start on the bound is refused by the solver
        if max(map(abs, wres(t, labellings(P)[lab][1]))) < 1e-10: out.append((0.0, 1.0)); break
    for phi0, lam0 in itertools.product(np.linspace(0, np.pi, starts, endpoint=False), np.linspace(0.15, 0.97, starts)):
        for lab in range(10):
            f = lambda x: wres(t, labellings(M(x[0], x[1], P))[lab][1])
            try: r = least_squares(f, [phi0, lam0], bounds=([-1, 0.03], [np.pi + 1, 1.0]), xtol=1e-15, ftol=1e-15, gtol=1e-15)
            except Exception: continue
            if max(map(abs, f(r.x))) < 1e-10 and ok(M(r.x[0], r.x[1], P)):
                phi, lam = r.x[0] % np.pi, r.x[1]
                if lam > 1 - 1e-7: phi, lam = 0.0, 1.0
                if not any(abs(phi - p) < 1e-5 and abs(lam - l) < 1e-5 for p, l in out): out.append((phi, lam))
    return out
def lean8(t):
    """Type 8 members from the Lean entry's family t8A..t8E (goldberg7VIII_fillsSpace), the proved one: it is Wikipedia's type 8.
    (incl_pilot's res(8) labels the sides differently and gives pentagons of no tiling type; found 15 Dec by the control.)"""
    pts = [(t**4-12*t**2+3, -6*t**3-6*t), (-t**4-8*t**2+9, 2*t**3+2*t), (t**4+4*t**2+3, 2*t**3+18*t), (-t**4-4*t**2-3, -2*t**3+14*t), (-t**4-20*t**2-3, -2*t**3-2*t)]
    P = [complex(x, y) for x, y in pts]
    if sum((P[i].conjugate() * P[(i+1) % 5]).imag for i in range(5)) < 0: P = P[::-1]
    return P
_member = member
def member(gt):
    if gt != 8: return _member(gt)
    while True:
        P = lean8(np.random.uniform(0.05, 1.5))
        if all(0 < x < np.pi - 1e-3 for x in angs(P)): return P
types = [int(c) for c in sys.argv[1]]; N = int(sys.argv[2]); S = int(sys.argv[3]); t0 = time.time()
ctrl = True; nmem = 0; tilted = []
for gt in types:
    for k in range(N):
        P = member(gt); nmem += 1
        A_ = angs(P); par = any(abs(A_[i] + A_[(i+1) % 5] - np.pi) < 1e-9 for i in range(5))
        found = {}
        for wt in range(2, 16):
            h = hits(P, wt, S)
            if h: found[wt] = h
        own = GOLD2WIKI[gt]
        if own is not None: ctrl &= any(l == 1.0 for _, l in found.get(own, []))
        else: ctrl &= any(l < 1 for _, l in found.get(2, []))
        inc = {wt: sorted((round(p, 4), round(l, 4)) for p, l in h if l < 1) for wt, h in found.items()}
        inc = {wt: h for wt, h in inc.items() if h}
        if inc: tilted.append((gt, k))
        print(f'Goldberg type {gt} member {k}: angles {np.round(np.degrees(A_), 2).tolist()} parallel sides: {par}; '
              f'tilted squeezes that tile: {{{", ".join(f"{wt}: {h[:4]}{" ..." if len(h) > 4 else ""} ({len(h)})" for wt, h in inc.items())}}}', flush=True)
print(f'{nmem} members, {time.time() - t0:.0f} s; members with a tilted squeeze that tiles: {tilted}')
print('FINAL ok' if ctrl else 'FINAL FAIL (control: own type at lam = 1, or type-2 glide squeezes, not found)')
