"""T1 tie, 8-XXX columns (30 Dec 2026): exact certificates for two arrangements of 8-XXX (member z9 = -3/4, frame
(x, y, z) -> (L x, sqrt3 y, z), the frame of P4XXX.lean), written by the Part III certificate core (gencert_core.py).

 STRIPS (no hexagonal column): every copy lies in a half-column, the prism over the half-hexagon (trapezoid)
   T = (0, 1), (1/2, 1/2), (1/2, -1/2), (0, -1) in the frame (y, z), filled by the piece and its glide image as in the column
   tiling. The trapezoids are laid as in a strip of parallelograms: T and T' = T turned by 180 degrees about the midpoint
   (1/4, 3/4) of its upper leg, period 3 along z; the strips are stacked along y with period 1/2 and NO shift along z.
   Motions: id; glide (x + 1/2, y, -z); T' (x, 1/2 - y, 3/2 - z); T' of the glide (x + 1/2, 1/2 - y, 3/2 + z).
   Lattice (1, 0, 0), (0, 1/2, 0), (0, 0, 3).
 SLID (a second filling of one column): the column tiling with the half y <= 0 slid by L/4 along the axis.
   Motions: id; (x + 1/4, -y, z); glide (x + 1/2, y, -z); (x + 3/4, -y, -z). Lattice (1, 0, 0), (0, 1, 0), (0, 1/2, 3/2).
Usage: gen_x30_t1.py <gencert_core.py> <out dir>; writes t1x30strip.lean.part and t1x30slid.lean.part (the Cert blocks).
With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as F
CORE, OUTD = sys.argv[1], sys.argv[2]
C = [(0, 0, -1), (1, 0, -1), (0, 0, F(-3, 4)), (1, 0, F(-3, 4)), (0, F(1, 4), F(-3, 4)), (1, F(1, 4), F(-3, 4)), (F(1, 12), F(1, 2), F(-1, 2)),
     (F(11, 12), F(1, 2), F(-1, 2)), (F(5, 12), F(1, 2), F(1, 2)), (F(7, 12), F(1, 2), F(1, 2)), (F(1, 2), 0, F(3, 4)), (F(1, 2), F(1, 4), F(3, 4))]
C = [tuple(F(x) for x in p) for p in C]
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
H = []
for a, b, c in itertools.combinations(C, 3):
    n = cross(sub(b, a), sub(c, a))
    if not any(n): continue
    l = dot(n, a); s = [dot(n, p) - l for p in C]
    if all(x <= 0 for x in s): pass
    elif all(x >= 0 for x in s): n = tuple(-x for x in n); l = -l
    else: continue
    g = max(abs(x) for x in n); n = tuple(x / g for x in n); l = l / g
    if (n, l) not in H: H.append((n, l))
print('faces of the piece', len(H))
assert len(H) == 8
D = lambda a, b, c: ((a, 0, 0), (0, b, 0), (0, 0, c))
ARR = {
  'strip': ([(D(1, 1, 1), (0, 0, 0)), (D(1, 1, -1), (F(1, 2), 0, 0)), (D(1, -1, -1), (0, F(1, 2), F(3, 2))), (D(1, -1, 1), (F(1, 2), F(1, 2), F(3, 2)))],
            [(1, 0, 0), (0, F(1, 2), 0), (0, 0, 3)], 't1x30strip'),
  'slid': ([(D(1, 1, 1), (0, 0, 0)), (D(1, -1, 1), (F(1, 4), 0, 0)), (D(1, 1, -1), (F(1, 2), 0, 0)), (D(1, -1, -1), (F(3, 4), 0, 0))],
           [(1, 0, 0), (0, 1, 0), (0, F(1, 2), F(3, 2))], 't1x30slid'),
}
src = open(CORE).read()
for key, (mots, basis, pfx) in ARR.items():
    print('==', key)
    env = dict(H=H, mots=mots, basis=basis, PFX=pfx, OUT=f'{OUTD}/{pfx}.core.part', __name__='core')
    exec(compile(src, CORE, 'exec'), env)
    X = env['X']; idx = [C.index(v) for v in X]; tets = [tuple(idx[i] for i in t) for t in env['tets']]
    q = lambda x: str(x) if x.denominator == 1 else f'{x.numerator} / {x.denominator}'
    v3 = lambda v: '![' + ', '.join(q(F(x)) for x in v) + ']'
    txt = (f'def {pfx}Mots : Fin 4 \u2192 Mot := ![\n' + ',\n'.join(f'  \u27e8![{", ".join(v3(r) for r in A)}], {v3(t)}\u27e9' for A, t in mots) + ']\n\n'
           + f'def {pfx}Normals : List Q3 :=\n  [' + ', '.join(v3(n) for n in env['normals']) + ']\n\n'
           + f'def {pfx}Basis : Fin 3 \u2192 Q3 := ![' + ', '.join(v3(b) for b in basis) + ']\n\n'
           + f'def {pfx}Cert : Cert where\n  corners := x30Corners\n  m := 4\n  mot := {pfx}Mots\n  basis := {pfx}Basis\n  reach := {env["reach"]}\n  normals := {pfx}Normals\n  tets := {tets}\n')
    open(f'{OUTD}/{pfx}.lean.part', 'w').write(txt)
# control that must fail: the strips with the turned half-hexagon T' replaced by T moved by (0, 0, 3/2) (copies overlap)
bad = [(D(1, 1, 1), (0, 0, 0)), (D(1, 1, -1), (F(1, 2), 0, 0)), (D(1, 1, 1), (0, 0, F(3, 2))), (D(1, 1, -1), (F(1, 2), 0, F(3, 2)))]
try:
    env = dict(H=H, mots=bad, basis=ARR['strip'][1], PFX='bad', OUT='/dev/null', __name__='core')
    exec(compile(src, CORE, 'exec'), env); print('CONTROL bad arrangement: ACCEPTED (control failed to fail)'); raise SystemExit(1)
except AssertionError:
    print('CONTROL bad arrangement (T moved instead of turned): rejected by the certificate core, as it must be')
# the cross-section check for STRIPS: no two trapezoids share a whole long side (so no union of two is a regular hexagon)
def trap(m):
    A, t = m; return [(A[1][1] * y + t[1], A[2][2] * z + t[2]) for (y, z) in [(0, 1), (F(1, 2), F(1, 2)), (F(1, 2), F(-1, 2)), (0, -1)]]
mots, basis, _ = ARR['strip']
longs = []
for i in (0, 2):                      # the two half-columns of the cell (motions 0 and 2; 1 and 3 are their glide images)
    for a, b in itertools.product(range(-3, 4), repeat=2):
        q = [(y + a * basis[1][1], z + b * basis[2][2]) for (y, z) in trap(mots[i])]
        L = [(q[k], q[(k + 1) % 4]) for k in range(4) if (lambda e: 3 * (e[0][0] - e[1][0]) ** 2 + (e[0][1] - e[1][1]) ** 2 == 4)((q[k], q[(k + 1) % 4]))]
        assert len(L) == 1, ('long side', q); longs.append(frozenset(L[0]))
shared = [s for s in set(longs) if longs.count(s) > 1]
print('STRIPS cross-section: trapezoids in the patch', len(longs), '; long sides shared by two trapezoids:', len(shared))
assert not shared
# control that must fail: the column tiling (x30Cert: motions id and the mirror y -> -y, lattice (0, 1), (1/2, 3/2) in (y, z))
longs = []
for A in (D(1, 1, 1), D(1, -1, 1)):
    for a, b in itertools.product(range(-3, 4), repeat=2):
        q = [(y + b * F(1, 2), z + a * 0 + b * F(3, 2)) for (y, z) in trap((A, (0, 0, 0)))]
        q = [(y + a, z) for (y, z) in q]
        L = [(q[k], q[(k + 1) % 4]) for k in range(4) if 3 * (q[k][0] - q[(k + 1) % 4][0]) ** 2 + (q[k][1] - q[(k + 1) % 4][1]) ** 2 == 4]
        longs.append(frozenset(L[0]))
shared_c = [s for s in set(longs) if longs.count(s) > 1]
print('CONTROL column tiling: long sides shared by two trapezoids (regular hexagons):', len(shared_c), '(must be > 0)')
ok = (not shared) and bool(shared_c)
print('FINAL ok' if ok else 'FINAL FAIL: the strips share a long side, or the control found none')
if not ok: raise SystemExit(1)
