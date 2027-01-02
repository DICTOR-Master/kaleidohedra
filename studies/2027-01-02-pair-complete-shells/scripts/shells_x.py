# CORRECTED COINCIDENCE COUNTS (2 Jan 2027): X as in Theorem 2 of the dodecahedron paper: axis-cone rays count by their class
# (one marker per class), the six mirror classes are left out. Per shell n, for four kinds of shell:
#   W: whole shell (control: XW(n) must equal F(n) - a(n));  P: whole parallelepiped shell, all corners of both halves of the
#   cells of layer n;  Q: the 8 corners of those cells;  C: cumulative (every corner of whole shells <= n).
# Pair-complete shells of the dodecahedron build (2 Jan 2027; DICTO's idea: "a new definition of shells for the heptahedra when
# pairs complete as a shell"; "could it step from first shell: half pair, to full pair steps after that"; with Claude (Anthropic)).
# PURPOSE: (1) does counting a direction once BOTH rays of a coincident pair have arrived (cumulative count) remove the n / n+1
# divisor offset behind Theorem 1 of the dodecahedron paper? (2) do pairs complete in regular steps (first ray at shell f, second
# at f + const), which would allow shells indexed by pair steps?
# DEFINITIONS (whole shells and corners exactly as whole_shells.py, reading R1, axis points left out):
#   a(n)  = classes (half-planes round the axis) holding a corner of whole shell n          [regression: must equal the table]
#   C(n)  = classes holding a corner of some whole shell m <= n                              [pair-complete, cumulative]
#   R3(n) = distinct 3D rays (exact) holding a corner of some whole shell m <= n;  Xc(n) = R3(n) - C(n) >= 0 (coincidences)
#   lag of a class with >= 2 rays = first arrival of its second ray - first arrival of its first ray (whole shells).
#   h(s): cumulative count, rays of level s that are not the first of their class (corrected X), with E = sum_{d|s} h(d).
# Usage: python3 shells_x.py NMAX    (exact integers in Z[sqrt5]; FINAL ok when the regression a(n) = table holds)
import sys, json, math, time
from collections import Counter, defaultdict
from math import gcd
import os
STUDY = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HERE = os.path.join(STUDY, '..', '2026-12-21-heptahedra-whole-shells', 'scripts') + os.sep
NMAX = int(sys.argv[1])
import os; os.chdir(HERE)
src = open(HERE + 'angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
import numpy as np
Sf = solids(); nm = 'dodecahedron'
body, scale, V, k = exact_body(nm, Sf)
Tf = [np.array(T, float) for T in Sf[nm]]
corners_ = np.unique(np.round(np.vstack([T[1:] for T in Tf]), 9), axis=0); R = max(np.linalg.norm(corners_, axis=1))
vtx = [c for c in corners_ if abs(np.linalg.norm(c) - R) < 1e-9]; Af = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
A = next(X for T in body for X in T if np.linalg.norm(vf(X) * scale - Af) < 1e-7)
AA = vdot(A, A); best = None
for T in body:
    for o in OFFS:
        X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
        if qsign(dd) == 0: continue
        if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
UV = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
def key3(T, t):
    X = comb(T, t)
    i = next(j for j in range(3) if X[j] != (0, 0))
    c = (X[i][0], -X[i][1])
    if qsign(c) < 0: c = (-c[0], -c[1])
    Y = [qmul(x, c) for x in X]; g = 0
    for y in Y: g = gcd(g, gcd(abs(y[0]), abs(y[1])))
    return tuple((y[0] // g, y[1] // g) for y in Y)
cache = {}
AXIS = {i for i, T in enumerate(body) if any(X == A or X == tuple((-x[0], -x[1]) for x in A) for X in T)}
assert len(AXIS) == 12, len(AXIS)
def ray(ci, al, be, ga):
    g = gcd(gcd(al, be), ga)
    if g == 0: return None
    t = (al // g, be // g, ga // g); kk = (ci, t)
    if kk in cache: return cache[kk]
    (u1, v1), (u2, v2), (u3, v3) = UV[ci]
    u = (t[0] * u1[0] + t[1] * u2[0] + t[2] * u3[0], t[0] * u1[1] + t[1] * u2[1] + t[2] * u3[1])
    v = (t[0] * v1[0] + t[1] * v2[0] + t[2] * v3[0], t[0] * v1[1] + t[1] * v2[1] + t[2] * v3[1])
    kc = key(u, v) if not (u == (0, 0) and v == (0, 0)) else None
    r = None if kc is None else (kc, key3(body[ci], t), ci in AXIS)
    cache[kk] = r
    return r
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
from collections import defaultdict as dd
def xcount(rays_by_class):
    sizes = sorted(((len(v), k) for k, v in rays_by_class.items()), reverse=True)
    mirror = {k for _, k in sizes[:6]}
    gap = (sizes[5][0], sizes[6][0]) if len(sizes) > 6 else None
    return len(rays_by_class), sum(len(v) - 1 for k, v in rays_by_class.items() if k not in mirror), gap
L = 4 * NMAX + 20; phi = list(range(L + 1))
for p_ in range(2, L + 1):
    if phi[p_] == p_:
        for k_ in range(p_, L + 1, p_): phi[k_] -= phi[k_] // p_
def Fb(n): return 162 if n == 0 else 12 * (sum(phi[m] for m in range(2, n + 2)) + sum(phi[m] for m in range(n + 2, 2 * n + 4) if m % 2)) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
CUBE = [(0,0,0),(2,0,0),(0,2,0),(0,0,2),(2,2,0),(2,0,2),(0,2,2),(2,2,2)]
AXSET = set(); out = []; cum = dd(dict); t0 = time.time(); ctrl = True
for n in range(NMAX + 1):
    W, P, Q = dd(set), dd(set), dd(set)
    for ci in range(len(body)):
        pw, pp, pq = set(), set(), set()
        for a, b, c in comps(n):
            for o in OFFS:
                pw.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2])); pp.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
                pp.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
            for e in CUBE: pq.add((2 * a + e[0], 2 * b + e[1], 2 * c + e[2]))
        if n >= 1:
            for a, b, c in comps(n - 1):
                for o in OFFS: pw.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
        for S_, pts in ((W, pw), (P, pp), (Q, pq)):
            for p in pts:
                r = ray(ci, *p)
                if r is None: continue
                if r[2]: AXSET.add(r[1])
                S_[r[0]].add(r[1])
                if S_ is W and r[1] not in cum[r[0]]: cum[r[0]][r[1]] = (n, r[2] and 0 or sum(x for x in p) // gcd(gcd(p[0], p[1]), p[2]))
    def fix(S_):  # a 3D ray of an axis cone (also when reached from a middle cone) counts as the class's one axis marker
        return {k: {('ax', k) if x in AXSET else x for x in v} for k, v in S_.items()}
    W, P, Q = fix(W), fix(P), fix(Q); cumf = fix({k: set(v) for k, v in cum.items()})
    row = dict(n=n)
    for nm_, S_ in (('W', W), ('P', P), ('Q', Q), ('C', cumf)):
        cl, x, gap = xcount(S_); row[nm_] = cl; row['X' + nm_] = x; row['gap' + nm_] = gap
    if n >= 1 and row['XW'] != Fb(n) - row['W']: ctrl = False
    out.append(row)
    print(f"PROGRESS {n / max(NMAX, 1):.3f} shell {n}: " + ' '.join(f"{k} {row[k]}" for k in ('W','XW','P','XP','Q','XQ','C','XC')) + f" ctrl {ctrl} t {time.time() - t0:.0f}s", flush=True)
# h(s) from the cumulative sets, corrected: axis rays merge into one marker (arrival = earliest), mirror classes left out
sizes = sorted(((len(v), k) for k, v in cum.items()), reverse=True); mirror = {k for _, k in sizes[:6]}
h = Counter()
for k, v in cum.items():
    if k in mirror: continue
    items = {}
    for x, (f, lv) in v.items():
        kk = ('ax',) if x in AXSET else x
        if kk not in items or (f, lv) < items[kk]: items[kk] = (f, lv)
    L_ = sorted(items.values())
    for f, lv in L_[1:]: h[lv] += 1
E = {s_: sum(h.get(d_, 0) for d_ in range(1, s_ + 1) if s_ % d_ == 0) for s_ in range(1, NMAX + 1)}
json.dump(dict(definitions=open(__file__).read().split('# Usage')[0], terms=out, control_XW_equals_F_minus_a=ctrl, h=sorted(h.items()), E=sorted(E.items())),
          open(os.path.join(STUDY, 'results', 'shells_x_%d.json' % NMAX), 'w'))
print('control XW(n) = F(n) - a(n) at every shell 1..NMAX:', ctrl)
print("FINAL ok" if ctrl else "FINAL FAIL")
