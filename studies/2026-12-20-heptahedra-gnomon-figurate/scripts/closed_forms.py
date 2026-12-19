# Closed forms for the heptahedra gnomon figurate numbers: check of the PROVED formulas (README, counting argument) against every
# exact term of gnomon_fig_*.json; an independent polynomial FIT (first d + 1 terms from n = 1, all later terms held out); the
# counts by stratum (cone interior / wall / ray / centre) that the proof uses; generating functions (sympy), each expanded and
# compared with the terms; controls. Usage: python3 closed_forms.py -> closed_forms.json, terms.txt, oeis_queries.json
import json, math
from fractions import Fraction as Fr
import sympy as sp
ORDER = ['D', 'I', 'C', 'T', 'O']
z = lambda n: 1 if n == 0 else 0
# name: (degree, formula(N, n), text). N = number of body pieces.
FORMS = {
 'Cs':     (2, lambda N, n: Fr(N * (n + 1) * (n + 2), 2), 'N(n+1)(n+2)/2'),
 'Vs':     (2, lambda N, n: Fr(N * (5 * n * n + 11 * n + 7), 2) + 4 - z(n), 'N(5n^2+11n+7)/2 + 4 - [n=0]'),
 'Es':     (2, lambda N, n: Fr(N * (12 * n * n + 27 * n + 16), 2) + 2, 'N(12n^2+27n+16)/2 + 2'),
 'Fs':     (2, lambda N, n: Fr(N * (n + 1) * (7 * n + 11), 2), 'N(n+1)(7n+11)/2'),
 'Fs_in':  (1, lambda N, n: Fr(3 * N * (n + 1), 2), '3N(n+1)/2'),
 'Fs_out': (2, lambda N, n: Fr(N * (n + 1) * (7 * n + 8), 2), 'N(n+1)(7n+8)/2'),
 'chi_s':  (2, lambda N, n: 2 - Fr(N * n * (n + 1), 2) - z(n), '2 - N n(n+1)/2 - [n=0]'),
 'Vs_new': (2, lambda N, n: Fr(N * (n + 1) * (4 * n + 7), 2) + 2 + z(n), 'N(n+1)(4n+7)/2 + 2 + [n=0]'),
 'C':      (3, lambda N, n: Fr(N * (n + 1) * (n + 2) * (n + 3), 6), 'N(n+1)(n+2)(n+3)/6'),
 'V':      (3, lambda N, n: Fr(N * (n + 1) * (n + 2) * (8 * n + 21), 12) + 2 * n + 3, 'N(n+1)(n+2)(8n+21)/12 + 2n + 3'),
 'E':      (3, lambda N, n: Fr(N * (n + 1) * (8 * n * n + 31 * n + 32), 4) + 2 * (n + 1), 'N(n+1)(8n^2+31n+32)/4 + 2(n+1)'),
 'F':      (3, lambda N, n: Fr(N * (n + 1) * (n + 2) * (14 * n + 33), 12), 'N(n+1)(n+2)(14n+33)/12'),
 'F_shared': (2, lambda N, n: Fr(3 * N * (n + 1) * (n + 2), 4), '3N(n+1)(n+2)/4'),
 'FR_in':  (3, lambda N, n: Fr(N * (n + 1) * (n + 2) * (2 * n + 3), 4), 'N(n+1)(n+2)(2n+3)/4'),
 'FR_out': (3, lambda N, n: Fr(2 * N * (n + 1) * (n + 2) * (n + 3), 3), '2N(n+1)(n+2)(n+3)/3'),
 'chi':    (3, lambda N, n: 1 - Fr(N * n * (n + 1) * (4 * n + 5), 12), '1 - N n(n+1)(4n+5)/12'),
 'B':      (3, lambda N, n: Fr(N * (n + 1) * (n + 2) * (8 * n + 21), 12) + 2 - Fr(N * n, 2), 'N(n+1)(n+2)(8n+21)/12 - Nn/2 + 2'),
}
SAME = [('ER', 'E'), ('FR', 'F')]            # cell-complex edges / faces equal the literal counts
# strata of the shell's own corners, edges, faces: [centre, rays, walls, cone interiors]
def strata(N, n):
    W, R = 3 * N // 2, N // 2 + 2
    V = [1, R, 2 * W, 0] if n == 0 else [0, 2 * R, W * (4 * n + 1), N * (5 * n * n - n + 2) // 2]
    E = [0, R, W * (5 * n + 3), N * (6 * n * n + 6 * n + 3)]
    F = [0, 0, W * (n + 1), N * (n + 1) * (7 * n + 8) // 2]
    return V, E, F
ANGLE_STUDY_NODES = {'D': [213, 694, 1474], 'I': [73, 234, 494], 'C': [87, 280, 592], 'T': [17, 50, 102], 'O': [31, 96, 200]}  # distinct nodes per shell, angle-sequence study
def lagrange(xs, ys, x):
    t = Fr(0)
    for i, xi in enumerate(xs):
        w = Fr(ys[i])
        for j, xj in enumerate(xs):
            if j != i: w *= Fr(x - xj, xi - xj)
        t += w
    return t
x, Ns = sp.symbols('x N')
out = {}; ok = True; lines = []; queries = []
data = {s: json.load(open(f'gnomon_fig_{s}.json')) for s in ORDER}
for s in ORDER:
    d = data[s]; N = d['N']; rows = d['rows']; nmax = d['NMAX']; res = {}
    ok &= all(d['checks'].values()) and d['W'] == 3 * N // 2 and d['R'] == N // 2 + 2
    lines.append(f"== {s}: N = {N} body pieces, {d['W']} walls, {d['R']} rays; shells 0..{nmax}; checks {d['checks']}")
    for name, (deg, f, txt) in FORMS.items():
        seq = [r[name] for r in rows]
        proved_ok = all(f(N, n) == seq[n] for n in range(nmax + 1))
        xs = list(range(1, deg + 2)); fit_ok = all(lagrange(xs, [seq[i] for i in xs], n) == seq[n] for n in range(1, nmax + 1))
        fit0 = lagrange(xs, [seq[i] for i in xs], 0)
        # generating function: P(x)/(1-x)^(deg+1) from the polynomial part (values at n >= 1 extended to n = 0) + correction at n = 0
        vals = [fit0] + [Fr(seq[k]) for k in range(1, deg + 1)]
        num = [sum((-1) ** k * math.comb(deg + 1, k) * vals[j - k] for k in range(j + 1)) for j in range(deg + 1)]
        corr = seq[0] - fit0
        G = sum(sp.Rational(c.numerator, c.denominator) * x ** j for j, c in enumerate(num)) / (1 - x) ** (deg + 1) + sp.Rational(corr.numerator, corr.denominator)
        ser = sp.Poly(sp.series(G, x, 0, nmax + 1).removeO(), x).all_coeffs()[::-1]; ser += [0] * (nmax + 1 - len(ser))
        gf_ok = [int(c) for c in ser] == seq
        res[name] = dict(formula=txt, proved_formula_equals_all_terms=proved_ok, fit_degree=deg, fit_holds_on_held_out=fit_ok,
                         correction_at_0=str(corr), gf_numerator=[str(c) for c in num], gf=str(sp.factor(G - sp.Rational(corr.numerator, corr.denominator))) + (f" + ({corr})" if corr else ''),
                         gf_expands_to_terms=gf_ok, terms=seq)
        ok &= proved_ok and fit_ok and gf_ok
        lines.append(f"{name} = {txt}: proved formula = all {nmax + 1} terms {proved_ok}; fit (deg {deg}, n = 1..{deg + 1}) holds on the rest {fit_ok}; g.f. [{', '.join(str(c) for c in num)}]/(1-x)^{deg + 1}{' + (' + str(corr) + ')' if corr else ''} expands to the terms {gf_ok}")
        lines.append("   " + ", ".join(str(v) for v in seq))
    for a, b in SAME:
        same = all(r[a] == r[b] for r in rows); ok &= same; res[a + '_equals_' + b] = same
    st_ok = all((r['strata_V'], r['strata_E'], r['strata_F']) == strata(N, r['n']) for r in rows); ok &= st_ok
    # controls
    c_pieces = all(r['Cs'] == N * (r['n'] + 1) * (r['n'] + 2) // 2 and r['C'] == N * (r['n'] + 1) * (r['n'] + 2) * (r['n'] + 3) // 6 for r in rows)
    c_euler = all(r['chi'] == r['V'] - r['ER'] + r['FR'] - r['C'] for r in rows) and all(r['chi_fine'] == r['chi'] for r in rows if 'chi_fine' in r) and rows[0]['chi'] == 1
    c_nodes = [r['Vs'] for r in rows[:3]] == ANGLE_STUDY_NODES[s]
    c_new = all(r['Vs_new'] == r['V'] - (rows[r['n'] - 1]['V'] if r['n'] else 0) for r in rows)
    c_faces = all(2 * r['FR_in'] + r['FR_out'] >= 7 * r['C'] and 2 * r['Fs_in'] + r['Fs_out'] == 7 * r['Cs'] for r in rows)
    wrong1 = sum(1 for r in rows if Fr(N * (5 * r['n'] ** 2 + 11 * r['n'] + 8), 2) + 4 - z(r['n']) != r['Vs'])       # deliberately wrong: 7 -> 8
    wrong2 = sum(1 for r in rows if Fr(N * (5 * r['n'] ** 2 + 11 * r['n'] + 7), 2) + 4 != r['Vs'])                   # without the n = 0 correction
    wrong3 = sum(1 for r in rows if 1 - Fr(N * r['n'] * (r['n'] + 1) * (4 * r['n'] + 4), 12) != r['chi'])            # deliberately wrong: 5 -> 4
    ctl = dict(pieces_N_T_and_N_Tet=c_pieces, euler_two_decompositions_and_core_is_ball=c_euler, nodes_equal_angle_study_shells_0_2=c_nodes,
               new_corners_are_first_differences=c_new, face_incidences=c_faces, strata_tables=st_ok,
               wrong_Vs_rejected_at=wrong1, Vs_without_n0_correction_rejected_at=wrong2, wrong_chi_rejected_at=wrong3)
    ok &= c_pieces and c_euler and c_nodes and c_new and c_faces and wrong1 == nmax + 1 and wrong2 == 1 and wrong3 == nmax
    lines.append(f"cell-complex edges = literal edges, faces = literal faces (numbers): {res['ER_equals_E']}, {res['FR_equals_F']}; strata tables {st_ok}; controls {ctl}")
    out[s] = dict(N=N, forms=res, controls=ctl)
    for name in ['Vs', 'Es', 'Fs', 'Fs_out', 'chi_s', 'Vs_new', 'V', 'E', 'F', 'FR_in', 'FR_out', 'chi', 'B']:
        seq = [abs(v) for v in res[name]['terms']]; st = 1 if name in ('chi_s', 'chi') else 0
        t = seq[st:st + 9]; queries.append((f"{s} {name}" + (' (abs, from n=1)' if st else ''), t))
        g = math.gcd(*t)
        if g > 1: queries.append((f"{s} {name} / {g}", [v // g for v in t]))
NORM = {'5n^2+11n+7 (2(Vs-4)/N)': lambda n: 5 * n * n + 11 * n + 7, '12n^2+27n+16 (2(Es-2)/N)': lambda n: 12 * n * n + 27 * n + 16,
        '(n+1)(7n+11) (2Fs/N)': lambda n: (n + 1) * (7 * n + 11), '(n+1)(7n+8) (2Fs_out/N)': lambda n: (n + 1) * (7 * n + 8),
        '(n+1)(4n+7) (2(Vs_new-2)/N)': lambda n: (n + 1) * (4 * n + 7),
        '(n+1)(n+2)(8n+21)/6 (2(V-2n-3)/N)': lambda n: (n + 1) * (n + 2) * (8 * n + 21) // 6,
        '(n+1)(8n^2+31n+32) (4(E-2n-2)/N)': lambda n: (n + 1) * (8 * n * n + 31 * n + 32),
        '(n+1)(n+2)(14n+33)/6 (2F/N)': lambda n: (n + 1) * (n + 2) * (14 * n + 33) // 6,
        '(n+1)(n+2)(2n+3)/2 (2FR_in/N)': lambda n: (n + 1) * (n + 2) * (2 * n + 3) // 2,
        'n(n+1)(4n+5)/6 from n=1 (2(1-chi)/N)': lambda n: (n + 1) * (n + 2) * (4 * n + 9) // 6,
        'n(n+1)/2 from n=1 ((2-chi_s)/N)': lambda n: (n + 1) * (n + 2) // 2,
        '(n+1)(n+2)(n+3)/6 (C/N, FR_out/(4N))': lambda n: (n + 1) * (n + 2) * (n + 3) // 6}
for k, f in NORM.items(): queries.append(('per-piece ' + k, [f(n) for n in range(10)]))
json.dump(out, open('closed_forms.json', 'w')); open('terms.txt', 'w').write("\n".join(lines) + "\n")
json.dump(queries, open('oeis_queries.json', 'w'))
print("\n".join(l for l in lines if not l.startswith('   ')))
print(len(queries), "OEIS queries written")
print("FINAL ok" if ok else "FINAL FAIL")
