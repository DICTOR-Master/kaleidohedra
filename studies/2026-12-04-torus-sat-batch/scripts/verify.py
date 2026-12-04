#!/usr/bin/env python3
"""Independent exact check of a torus model (rational kinds R12, TRDP; integer arithmetic only), after
studies/2026-12-03-three-piece-solid/scripts/verify_tiling.py (with Claude (Anthropic)):
  (1) all placed copies and their lattice translates within reach have pairwise disjoint interiors (separating axes: face normals
      and edge x edge cross products, computed here from the vertices, not from the search code);
  (2) the sum of the copies' volumes equals det(lattice) (exact, 6 x volume by a fan of tetrahedra);
  (3) negative control: the same model with copy 0 shifted by one unit must FAIL (1);
  (4) R12 only: the wedge combination round every generic point of every edge (sample points between all crossing parameters), in
      exact rationals; lists which of #93's ten combinations occur.
Usage: verify.py RESULT.json"""
import sys, os, json, itertools, math
from fractions import Fraction as Fr
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kinds
r = json.load(open(sys.argv[1]))
if r['kind'] in ('R12', 'TRDP'): spec = {'R12': kinds.r12, 'TRDP': kinds.trdp}[r['kind']]()
else:   # 5 Dec: unions of the TRD trapezoid pyramid (run_shapes.py); templates as written by the search, integer TRDP coordinates
    spec = {'templates': json.load(open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[1])), 'templates.json')))[r['kind']]}
L = np.array(r['lattice'], dtype=np.int64)
P = [np.array(spec['templates'][p['template']], dtype=np.int64) + np.array([int(a) for a, b in p['apex_exact']]) for p in r['tiling']]
def hull_faces(V):
    F = []
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = np.cross(V[b] - V[a], V[c] - V[a])
        if not n.any(): continue
        s = (V - V[a]) @ n
        if (s <= 0).all() or (s >= 0).all():
            if (s >= 0).all(): n = -n                      # outward: n.x <= n.V[a] on the piece
            g = np.gcd.reduce(np.abs(n)); n = n // g
            if not any((n == m[0]).all() for m in F): F.append((n, int(n @ V[a])))
    return F
def hull_edges(V, F):
    Ed = []
    for i, j in itertools.combinations(range(len(V)), 2):
        on = [k for k, (n, o) in enumerate(F) if n @ V[i] == o and n @ V[j] == o]
        if len(on) >= 2: Ed.append((i, j, on[:2]))
    return Ed
FE = []
for V in P:
    F = hull_faces(V); FE.append((F, hull_edges(V, F)))
def vol6(V, F):
    tot = 0; c = V[0]
    for n, o in F:
        f = [v for v in V if n @ v == o]
        if len(f) < 3: continue
        # fan the face from f[0] in cyclic order (sort by angle in the face plane)
        cen = np.mean(f, 0); u = f[0] - cen; w = np.cross(n, u)
        f = sorted(f, key=lambda p: math.atan2((p - cen) @ w, (p - cen) @ u))
        for k in range(1, len(f) - 1): tot += abs(int(round(np.linalg.det(np.array([f[0] - c, f[k] - c, f[k + 1] - c], dtype=float)))))
    return tot
def separated(A, FA, EA, B, FB, EB):
    axes = [n for n, o in FA] + [n for n, o in FB] + [np.cross(A[j] - A[i], B[l] - B[k]) for i, j, _ in EA for k, l, _ in EB]
    for n in axes:
        if not n.any(): continue
        pa, pb = A @ n, B @ n
        if pa.max() <= pb.min() or pb.max() <= pa.min(): return True
    return False
def check(P):
    bad = checked = 0; R = max(np.abs(V - V.mean(0)).max() for V in P) * 2 + 1
    for i, j in itertools.product(range(len(P)), repeat=2):
        for k in itertools.product(range(-2, 3), repeat=3):
            if i == j and not any(k): continue
            t = np.array(k) @ L; B = P[j] + t
            if np.abs(P[i].mean(0) - B.mean(0)).max() > R: continue
            checked += 1
            if not separated(P[i], *FE[i], B, *FE[j]): bad += 1
    return checked, bad
checked, bad = check(P)
det = abs(round(np.linalg.det(L.astype(float)))); v = sum(vol6(V, F[0]) for V, F in zip(P, FE))
print(f'kind {r["kind"]}: {len(P)} copies, sum 6*vol = {v}, 6*det = {6*det}; pairs checked {checked}; overlaps {bad}')
ok = bad == 0 and v == 6*det
print('VERIFIED: a periodic tiling of space' if ok else 'FAILED')
P2 = [p.copy() for p in P]; P2[0] = P2[0] + np.array([1, 0, 0]); c2, b2 = check(P2)
print(f'negative control (copy 0 shifted by (1,0,0)): overlaps {b2} -> ' + ('FAILED as required' if b2 > 0 else 'NOT DETECTED (control broken)'))
out = {'verified': ok, 'pairs': checked, 'overlaps': bad, 'negative_control_overlaps': b2}
if r['kind'] == 'R12':
    lifts = [(i, np.array(k) @ L) for i in range(len(P)) for k in itertools.product(range(-2, 3), repeat=3)]
    def types_at(pw, w):
        ts = []
        for i, t in lifts:
            F, Ed = FE[i]; g = [w*(o + int(n @ t)) - int(n @ pw) for n, o in F]
            if min(g) < 0: continue
            z = [k for k, x in enumerate(g) if x == 0]
            if not z: ts.append('I')
            elif len(z) == 1: ts.append('F')
            elif len(z) == 2:
                n1, n2 = F[z[0]][0].astype(float), F[z[1]][0].astype(float)
                ts.append(int(round(math.degrees(math.acos(-(n1 @ n2)/np.linalg.norm(n1)/np.linalg.norm(n2))))))
            else: ts.append('V')
        return ts
    combos = {}
    for i, V in enumerate(P):
        F, Ed = FE[i]
        for a_, b_, _ in Ed:
            a, b = V[a_], V[b_]; d = b - a; ts = {Fr(0), Fr(1)}
            for j, t in lifts:
                if np.abs(P[j].mean(0) + t - (a + b)/2).max() > 8: continue
                for n, o in FE[j][0]:
                    den = int(n @ d)
                    if den:
                        x = Fr(int(o + n @ t - n @ a), den)
                        if 0 < x < 1: ts.add(x)
            ts = sorted(ts)
            for t0, t1 in zip(ts, ts[1:]):
                t = (t0 + t1)/2; pw = a*t.denominator + t.numerator*d
                tt = types_at(pw, t.denominator)
                key = 'F' if 'F' in tt else 'E'
                c = {}
                for x in tt: c[x] = c.get(x, 0) + 1
                name = key + ''.join(str(c.get(x, 0)) for x in (60, 90, 120))
                assert 'I' not in c and 'V' not in c, c
                combos[name] = combos.get(name, 0) + 1
    print('wedge combinations at generic edge points (count of sub-segments):', dict(sorted(combos.items())))
    out['combinations'] = combos
json.dump(out, open(sys.argv[1].replace('.json', '.verify.json'), 'w'), indent=1)
print('FINAL ok' if ok and b2 > 0 else 'FINAL FAIL')
