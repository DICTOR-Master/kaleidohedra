# 7-V volume block for lean/Hepta7VT.lean (replaces the cone-from-A dissection written by gen_t5.py). With Claude (Anthropic).
# Fan of the type-5 pentagon from A: triangles ABC, ACD, ADE; each triangular prism (a, p, q | a', p', q') cut into the three
# tetrahedra (a p q a'), (p q a' p'), (q a' p' q'). Every orientation is h * cross(p, q), and
#   2 cross(B, C) = sq3 c1 + c2 (= hB),  2 cross(C, D) = hD + hB,  2 cross(D, E) = -(sq3 c1 + 3 c2) (= hE),
# so every sign and every separating inequality is linear in hB, hE, hD times h (no region-wide nonlinear certificate needed;
# the cone dissection needed c1 > 1/2, true on the region but out of nlinarith's reach).
# Separators: inside a prism the planes through (p, q, a') and (q, a', p'); across prisms the vertical planes through A and C
# (prism ABC against ACD and ADE) and through A and D (ACD against ADE).
# Usage: python3 gen_t5_vol.py OUT.lean   (writes the block; prints the exact checks; FINAL ok when all pass)
import sys
import sympy as sp

c1, c2 = sp.symbols('c1 c2', real=True)
h = sp.symbols('h', positive=True)
S3 = sp.sqrt(3)
A = sp.Matrix([0, 0]); E = sp.Matrix([1, 0]); B = sp.Matrix([sp.Rational(1, 2), -S3 / 2]); C = sp.Matrix([c1, c2])
R120m = sp.Matrix([[-sp.Rational(1, 2), S3 / 2], [-S3 / 2, -sp.Rational(1, 2)]])   # rotation by -120 degrees
D = sp.expand(C + R120m * (B - C))
assert sp.expand(D - sp.Matrix([3 * c1 / 2 - S3 * c2 / 2 - 1, S3 * c1 / 2 + 3 * c2 / 2])) == sp.zeros(2, 1), D
PENT = [A, B, C, D, E]
PS = [sp.Matrix([P[0], P[1], 0]) for P in PENT] + [sp.Matrix([P[0], P[1], h]) for P in PENT]
HB = S3 * c1 + c2; HE = -(S3 * c1 + 3 * c2); HD = S3 * (c1 ** 2 - c1 + c2 ** 2) + c2


def cross2(p, q): return sp.expand(p[0] * q[1] - p[1] * q[0])


def lean(x):
    x = sp.expand(sp.sympify(x))
    return '(' + sp.sstr(x).replace('**', '^').replace('sqrt(3)', 'sq3') + ')'


def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'


def lin_pos(x):
    """x (times h or not) is a combination a hB + b hE + d hD (+ h-multiples) with a, b, d >= 0 not all 0: exact check."""
    a, b, d = sp.symbols('a b d')
    for mult in (1, h):
        sol = sp.solve(sp.Poly(sp.expand(x - mult * (a * HB + b * HE + d * HD)), c1, c2, h).coeffs(), [a, b, d], dict=True)
        for s in sol:
            vals = [s.get(t, 0) for t in (a, b, d)]
            if all(v.is_number and v >= 0 for v in vals) and any(v > 0 for v in vals): return vals
    return None


checks = []
assert lin_pos(2 * cross2(B, C)) and lin_pos(2 * cross2(C, D)) and lin_pos(2 * cross2(D, E)), 'fan orientations'
checks.append('fan orientations: 2 cross(B,C) = hB, 2 cross(C,D) = hD + hB, 2 cross(D,E) = hE')
tets = []
for (a, p, q) in ((0, 1, 2), (0, 2, 3), (0, 3, 4)):
    for t in ((a, p, q, a + 5), (p, q, a + 5, p + 5), (q, a + 5, p + 5, q + 5)):
        P0, P1, P2, P3 = [PS[i] for i in t]
        Dt = sp.expand((P1 - P0).dot((P2 - P1).cross(P3 - P2)))
        w_ = lin_pos(Dt) and 1 or (lin_pos(-Dt) and -1)
        assert w_, ('sign', t, Dt)
        tets.append((t, Dt, w_))
total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
target = sp.expand(sp.Rational(3, 2) * S3 * (c1 ** 2 + c2 ** 2) / 6 * h)
assert sp.expand(total - target) == 0, (total, target)
checks.append(f'9 tetrahedra, every sign exact-linear; volumes sum to {target}')


def plane(i, j, k):
    n = sp.Matrix([sp.expand(x) for x in (PS[j] - PS[i]).cross(PS[k] - PS[i])])
    return n, sp.expand(n.dot(PS[i]))


def vert(V):     # vertical plane through A and V: inner N x = cross(V, x)
    return sp.Matrix([-V[1], V[0], 0]), sp.Integer(0)


prism = [i // 3 for i in range(9)]
seps = {}
for j in range(9):
    for i in range(j):
        if prism[i] != prism[j]:
            N, c = vert(C) if prism[i] == 0 else vert(D)
        else:
            a, p, q = ((0, 1, 2), (0, 2, 3), (0, 3, 4))[prism[i]]
            N, c = plane(p, q, a + 5) if i % 3 == 0 else plane(q, a + 5, p + 5)
        sa = [sp.expand(N.dot(PS[v]) - c) for v in tets[i][0]]
        sb = [sp.expand(N.dot(PS[v]) - c) for v in tets[j][0]]
        # orient: earlier tet <= c
        if all(x == 0 or lin_pos(-x) for x in sa) and all(x == 0 or lin_pos(x) for x in sb): pass
        elif all(x == 0 or lin_pos(x) for x in sa) and all(x == 0 or lin_pos(-x) for x in sb): N, c = -N, -c
        else: raise AssertionError(('separator', i, j, sa, sb))
        # a coordinate of fixed sign
        nz = None
        for r in range(3):
            if N[r] != 0 and N[r].is_number: nz = (r, 'gt' if N[r] > 0 else 'lt', True); break
            if lin_pos(N[r]): nz = (r, 'gt', False); break
            if lin_pos(-N[r]): nz = (r, 'lt', False); break
        assert nz, ('nz', i, j, N)
        seps[(i, j)] = (N, c, nz)
checks.append(f'{len(seps)} separating planes, every inequality exact-linear (or an equality)')

HINTS = ('hB.le, hE.le, hD.le, hh.le, mul_pos hB hh, mul_pos hE hh, mul_pos hD hh, sq3_mul, sq3_pos, '
         'congrArg (· * h) sq3_mul, congrArg (· * (c1 * h)) sq3_mul, congrArg (· * (c2 * h)) sq3_mul, '
         'congrArg (· * (c1 * c1 * h)) sq3_mul, congrArg (· * (c2 * c2 * h)) sq3_mul, congrArg (· * (c1 * c2 * h)) sq3_mul, '
         'congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul')
NLH = f'first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [{HINTS}]'
HY = ('(hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) '
      '(hh : 0 < h)')
PT = [vec(p) for p in PS]
L = []
w = L.append
for i, (tq, Dt, sg) in enumerate(tets):
    w(f'def t5T{i} (c1 c2 h : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[q] for q in tq)}}}')
w('')
VOL = lean(target)
TV = f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> {NLH})'
w('set_option maxHeartbeats 8000000 in')
w(f'theorem t5_volume {HY} : ENNReal.ofReal {VOL} ≤ volume (t5 c1 c2 h) := by')
for i in range(len(tets)):
    w(f'  have tsub{i} : t5T{i} c1 c2 h ⊆ t5 c1 c2 h := by')
    w(f'    unfold t5T{i}; apply convexHull_min _ (convex_t5 c1 c2 h)')
    w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
    w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [t5Pts])')
expr = 'tsub0'
for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
w('  have hsub : ' + ' ∪ '.join(f't5T{i} c1 c2 h' for i in range(len(tets))) + ' ⊆ t5 c1 c2 h :=')
w('    ' + expr)
for i, (tq, Dt, sg) in enumerate(tets):
    absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
    w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume (t5T{i} c1 c2 h) := tet_vol (by')
    w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
for j in range(1, len(tets)):
    parts = []
    for i in range(j):
        N, c0, (r, gl, num) = seps[(i, j)]
        nzt = f'(ne_zero_of_coord {r} (by simp))' if num else f'(ne_zero_of_coord {r} (ne_of_{gl} (by simp; nlinarith [{HINTS}])))'
        parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzt} {lean(c0)} {TV} {TV})')
    ex = parts[0]
    for q in parts[1:]: ex = f'(null_union {ex} {q})'
    w(f'  have n{j} : volume ((' + ' ∪ '.join(f't5T{i} c1 c2 h' for i in range(j)) + f') ∩ t5T{j} c1 c2 h) = 0 := {ex}')
w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
Vs = [lean(sg * Dt / 6) for _, Dt, sg in tets]
w(f'  have hsum : ENNReal.ofReal {VOL} ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
w(f'    rw [show {VOL} = ' + ' + '.join(Vs) + ' by ring]')
ex = 'le_rfl'
for _ in range(len(tets) - 1): ex = f'hs _ _ _ ({ex})'
w(f'    exact {ex}')
w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
ex = 'v0'
for j in range(1, len(tets)): ex = f'(union_ge (tet_meas _ _ _ _) n{j} {ex} v{j})'
w(f'  exact {ex}')
w('')
open(sys.argv[1], 'w').write('\n'.join(L) + '\n')
for c in checks: print(c)
print('VOL', VOL)
ok = len(tets) == 9 and len(seps) == 36 and sp.expand(total - target) == 0 and len(checks) == 3
print('FINAL ok' if ok else 'FINAL FAIL')
