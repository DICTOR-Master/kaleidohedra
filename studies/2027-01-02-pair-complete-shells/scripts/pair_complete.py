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
# Usage: python3 pair_complete.py NMAX    (exact integers in Z[sqrt5]; FINAL ok when the regression a(n) = table holds)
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
def ray(ci, al, be, ga):
    g = gcd(gcd(al, be), ga)
    if g == 0: return None
    t = (al // g, be // g, ga // g); kk = (ci, t)
    if kk in cache: return cache[kk]
    (u1, v1), (u2, v2), (u3, v3) = UV[ci]
    u = (t[0] * u1[0] + t[1] * u2[0] + t[2] * u3[0], t[0] * u1[1] + t[1] * u2[1] + t[2] * u3[1])
    v = (t[0] * v1[0] + t[1] * v2[0] + t[2] * v3[0], t[0] * v1[1] + t[1] * v2[1] + t[2] * v3[1])
    r = None if (u == (0, 0) and v == (0, 0)) else (key(u, v), key3(body[ci], t), sum(t))
    cache[kk] = r
    return r
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
cumC = set(); first3 = {}; cls_of = {}; level3 = {}; out = []; t0 = time.time()
for n in range(NMAX + 1):
    shC = set()
    for ci in range(len(body)):
        pts = set()
        for a, b, c in comps(n):
            for o in OFFS: pts.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
        if n >= 1:
            for a, b, c in comps(n - 1):
                for o in OFFS: pts.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
        for p in pts:
            r = ray(ci, *p)
            if r is None: continue
            shC.add(r[0]); cumC.add(r[0])
            if r[1] not in first3: first3[r[1]] = n; cls_of[r[1]] = r[0]; level3[r[1]] = r[2]
    out.append(dict(n=n, a=len(shC), C=len(cumC), R3=len(first3), Xc=len(first3) - len(cumC)))
    print(f"PROGRESS {n / max(NMAX, 1):.3f} shell {n}: a {len(shC)} C {len(cumC)} R3 {len(first3)} Xc {len(first3) - len(cumC)} t {time.time() - t0:.0f}s", flush=True)
# lags inside classes (rays whose first arrival is <= NMAX)
byc = defaultdict(list)
for r3, f in first3.items(): byc[cls_of[r3]].append((f, level3[r3]))
lag = Counter(); first_shell_of_pairs = Counter(); examples = []
for c, L in byc.items():
    if len(L) < 2: continue
    L.sort(); lag[L[1][0] - L[0][0]] += 1; first_shell_of_pairs[L[0][0]] += 1
    if len(examples) < 12 and L[1][0] - L[0][0] > 0: examples.append(L[:3])
# h(s): rays of level s that are not the first ray of their class (completing rays), by level; and by (arrival, level)
h = Counter(); h_arr = Counter()
for c, L in byc.items():
    for f, lv in L[1:]:
        h[lv] += 1; h_arr[(f, lv)] += 1
ref = json.load(open(HERE + '../results/whole_shells_R1.json'))['dodecahedron']['whole_R1']
reg = [r['a'] for r in out] == ref[:NMAX + 1]
res = dict(definitions=open(__file__).read().split('# Usage')[0], terms=out, lag=sorted(lag.items()),
           first_shell_of_classes_with_2plus=sorted(first_shell_of_pairs.items()), examples=examples, regression=reg,
           h=sorted(h.items()), h_arrival=sorted([list(k) + [v] for k, v in h_arr.items()]))
json.dump(res, open(os.path.join(STUDY, 'results', 'pair_complete_%d.json' % NMAX), 'w'))
print('lag counts (second arrival - first arrival, classes with >= 2 rays):', sorted(lag.items())[:25])
print('examples (first arrival, level):', examples[:6])
print('regression a(n) = whole-shell table:', reg)
print("FINAL ok" if reg else "FINAL FAIL")
