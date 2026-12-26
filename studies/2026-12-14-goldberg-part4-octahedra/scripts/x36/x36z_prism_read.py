"""8-XXXVI worked from the drawing (27 Dec 2026), DICTO's readings: a sloping hexagonal prism sliced from bottom to top, "maybe not
a perfect diagonal slice, leaving a small face". The drawing read by hand (1981 p. 335, 200 dpi page px): the solid upper part has
ten visible points L, T1, T2, R (top), ML, A, M1, M2, D, MR (on the middle line), and the dashed verticals from T1, T2 end at M1, M2,
read as two hidden corners H1, H2 drawn there; 16 lines. Candidates: every plane through two corners of a hexagonal prism (all
four bases of x36z_prism_slices.py), each pencil interval sampled at SAMP planes (the metric varies inside a combinatorial class),
pieces with 8 faces and 10 to 12 corners. For each: every labelling of the drawn points by distinct corners with every drawn line
an edge (TOL lines may be missing), then the best parallel projection (2x3 map + offset, least squares); residual = rms px.
Usage: x36z_prism_read.py. With Claude (Anthropic)."""
import sys, os, itertools, math
from fractions import Fraction as R
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', '2026-12-23-goldberg-part6-decahedra', 'scripts'))
from exact_cuts import hullH, piece, signature
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
PTS = {'L': (700, 494), 'T1': (755, 437.5), 'T2': (857.5, 437.5), 'R': (914, 492.5), 'ML': (700, 551), 'A': (715, 551),
       'M1': (752.5, 551), 'M2': (860, 551), 'D': (897.5, 551), 'MR': (914, 551), 'H1': (752.5, 551), 'H2': (860, 551)}
LINES = 'T1-T2 T1-L T2-R L-ML R-MR ML-A A-M1 M1-M2 M2-D D-MR L-A L-M1 R-D R-M2 T1-H1 T2-H2'
HISE = [tuple(e.split('-')) for e in LINES.split()]
# NOMID=1: the five segments along the middle line lie in the cut, seen edge on, which hides which of its edges are drawn where;
# they are dropped as constraints (the points on the line stay)
if os.environ.get('NOMID'): HISE = [e for e in HISE if e not in [('ML', 'A'), ('A', 'M1'), ('M1', 'M2'), ('M2', 'D'), ('D', 'MR')]]
TOL = int(os.environ.get('TOL', 0)); SAMP = int(os.environ.get('SAMP', 7))
BASES = {'reg': [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)], 'cs1': [(3, 0), (2, 2), (-1, 2), (-3, 0), (-2, -2), (1, -2)],
         'cs2': [(2, 0), (1, 3), (-2, 1), (-2, 0), (-1, -3), (2, -1)], 'ns1': [(0, 0), (4, 0), (5, 2), (3, 4), (0, 4), (-1, 2)]}
names = list(PTS); X = np.array([PTS[n] for n in names], float)
order = sorted(names, key=lambda n: -sum(n in e for e in HISE))
def read(V, E):
    """all labellings (drawn point -> distinct corner) with at most TOL drawn lines missing; best rms"""
    adj = {i: set() for i in range(len(V))}
    for i, j in E: adj[i].add(j); adj[j].add(i)
    P3 = np.array([[float(c) for c in v] for v in V]); best = [1e9, None, 0]
    def rec(k, m, miss):
        if k == len(order):
            best[2] += 1; idx = [m[n] for n in names]; A = np.hstack([P3[idx], np.ones((len(idx), 1))])
            sol, *_ = np.linalg.lstsq(A, X, rcond=None); r = math.sqrt(((A @ sol - X) ** 2).sum(1).mean())
            if r < best[0]: best[0], best[1] = r, dict(m)
            return
        n = order[k]; used = set(m.values())
        for v in range(len(V)):
            if v in used: continue
            mm = miss + sum(1 for a, b in HISE if (a == n and b in m and m[b] not in adj[v]) or (b == n and a in m and m[a] not in adj[v]))
            if mm <= TOL: m[n] = v; rec(k + 1, m, mm); del m[n]
    rec(0, {}, 0); return best
res = []; nclass = 0
for bname, HEX in BASES.items():
    C = [(R(x), R(y), R(0)) for x, y in HEX] + [(R(x), R(y), R(1)) for x, y in HEX]; PR = hullH(C)
    for P, Q in itertools.combinations(C, 2):
        w = sub(Q, P); a = (R(1), R(0), R(0)) if (w[1] or w[2]) else (R(0), R(1), R(0)); e1 = cr(w, a); e2 = cr(w, e1); th = []
        for Vx in C:
            r = sub(Vx, P); al, be = dot(e2, r), -dot(e1, r)
            if al == 0 and be == 0: continue
            for s in (1, -1): th.append(math.atan2(float(s * be), float(s * al)))
        th = sorted(set(round(t, 12) for t in th))
        for k, t0 in enumerate(th):
            t1 = th[(k + 1) % len(th)] + (2 * math.pi if k + 1 == len(th) else 0)
            if t1 - t0 < 1e-9: continue
            nclass += 1
            for s in range(1, SAMP + 1):
                m_ = t0 + (t1 - t0) * s / (SAMP + 1)
                al, be = R(math.cos(m_)).limit_denominator(10 ** 5), R(math.sin(m_)).limit_denominator(10 ** 5)
                n = tuple(al * x + be * y for x, y in zip(e1, e2)); d = dot(n, P)
                try: V, F = piece(PR + [(n, d)]); nf, ne, fv = signature(V, F)
                except Exception: continue
                if nf != 8 or not 10 <= len(V) <= 12: continue
                H = hullH(V); E = [(i, j) for i in range(len(V)) for j in range(i + 1, len(V)) if sum(1 for nn, c in H if dot(nn, V[i]) == c and dot(nn, V[j]) == c) >= 2]
                r, lab, nl = read(V, E)
                if lab: res.append((r, bname, fv, nl, str(n), str(d), {k_: tuple(map(str, V[v])) for k_, v in lab.items()}))
res.sort(key=lambda t: t[0])
print(f'pencil classes {nclass}; pieces with a labelling consistent with the drawn lines (TOL {TOL}): {len(res)}')
for r in res[:8]: print(f'  rms {r[0]:.1f} px  base {r[1]}  code {r[2]}  labellings {r[3]}  plane n={r[4]} d={r[5]}\n     {r[6]}')
print('FINAL ok' if nclass > 0 else 'FINAL FAIL')     # ok = the search ran over every pencil; the result is printed above either way
