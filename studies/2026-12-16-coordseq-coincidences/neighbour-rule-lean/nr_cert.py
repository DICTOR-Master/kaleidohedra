"""NEIGHBOUR RULE: certificates for the Lean proof (Fable for DICTO, 17 Dec 2026). Purpose: for every local case of the neighbour rule
(a lower or an upper atom; the three Haegg signs that fix the atoms at squared distance <= 41 from it) produce, in exact rational
arithmetic, what the Lean proof needs, and write the Lean modules:
   K   the places (x, y, C) of the atoms at squared distance <= 41 (unit: a third of the bond; squared distance 8 (x^2 - xy + y^2) + C^2)
   N   the places of the steps of the network (the lists nbrL / nbrU of the Lean module NeighbourRule.Window)
   for every place of N: a WITNESS point (X, Y, Z), on the plane between the atom and the place, strictly nearer to the atom than to
       every other place of K, at squared distance <= 41/4 from the atom
   for every other place of K: a FARKAS certificate: at most three other places r_i of K, multipliers l_i >= 0 (not all 0) and m with
       sum l_i L_{r_i} + m L_{r0} = constant <= 0 as functions of the point, L_r = squared distance to r minus squared distance to the
       atom: no point of the plane L_{r0} = 0 has all L_{r_i} > 0
Frame: the place (x, y, C) is the point (sqrt2 (2x - y), sqrt6 y, C); a point (X, Y, Z) stands for (sqrt2 X, sqrt6 Y, Z); then
L_r(X, Y, Z) = Q(r) - 4 (2x - y) X - 12 y Y - 2 C Z, all rational.
Why three signs are enough (proved in Lean, NeighbourRule.Basic / Window): every point of space is within squared distance 41/4 of an
atom, so only atoms at squared distance <= 41 matter, and these lie in six layers fixed by three signs.
CONTROLS (all must pass): every certificate is re-checked exactly; the totals 16/14/13/11; and, with --control, the 192 windows x 2
atoms = 384 exact cells of cc_nbr_proof.py are recomputed and compared: the atoms at squared distance <= 41 must be K and the atoms
whose plane carries a face must be N, for the local case of each cell.
With Claude (Anthropic). Usage: nr_cert.py OUTDIR [--control]   (run where compute is allowed)"""
import sys, os, json, itertools
from fractions import Fraction as Fr

TRI = {True: [(1, 0), (0, 1), (-1, -1)], False: [(-1, 0), (0, -1), (1, 1)]}
HEX6 = [(1, -1), (2, 1), (-1, 1), (1, 2), (-2, -1), (-1, -2)]
def sg(s): return 1 if s else -1
def Q(r): x, y, C = r; return 8 * (x * x - x * y + y * y) + C * C
def layers(par, s):
    """height difference C -> class of x + y modulo 3, for the six layers (the Lean definitions PL / PU)"""
    s1, s2, s3 = (sg(t) for t in s)
    if par == 'L': return {-5: -s2 - s1, -4: -s2, -1: -s2, 0: 0, 3: 0, 4: s3}
    return {-4: -s1, -3: 0, 0: 0, 1: s2, 4: s2, 5: s2 + s3}
def places(par, s):
    out = []
    for C, c in layers(par, s).items():
        for x in range(-3, 4):
            for y in range(-3, 4):
                if (x + y - c) % 3 == 0 and Q((x, y, C)) <= 41: out.append((x, y, C))
    return sorted(out, key=lambda r: (Q(r), r[2], r[0], r[1]))
def nbr(par, s):
    """the Lean lists nbrL / nbrU, in their order"""
    s1, s2, s3 = s
    at = lambda C, l: [(x, y, C) for x, y in l]
    if par == 'L':
        return at(0, HEX6) + [(0, 0, 3)] + at(-1, TRI[not s2]) + (at(4, TRI[s3]) if s3 == s2 else []) + \
               (at(-4, TRI[not s2]) if s2 == s1 else [(0, 0, -5)])
    return at(0, HEX6) + [(0, 0, -3)] + at(1, TRI[s2]) + (at(4, TRI[s3]) if s3 == s2 else [(0, 0, 5)]) + \
           (at(-4, TRI[not s2]) if s2 == s1 else [])
def total(par, s):
    s1, s2, s3 = s
    if par == 'L': return 10 + (3 if s3 == s2 else 0) + (3 if s2 == s1 else 1)
    return 10 + (3 if s3 == s2 else 1) + (3 if s2 == s1 else 0)
def grad(r): x, y, C = r; return (Fr(4 * (2 * x - y)), Fr(12 * y), Fr(2 * C))
def L(r, p): g = grad(r); return Q(r) - g[0] * p[0] - g[1] * p[1] - g[2] * p[2]
def rho2(p): return 2 * p[0] ** 2 + 6 * p[1] ** 2 + p[2] ** 2
def det3(M):
    return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
            + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def solve3(M, b):
    d = det3(M)
    if d == 0: return None
    out = []
    for c in range(3):
        Mc = [row[:] for row in M]
        for r in range(3): Mc[r][c] = b[r]
        out.append(det3(Mc) / d)
    return out
def analyse(r0, others):
    """('witness', point) or ('farkas', [(r, l), ...], m, constant) for the place r0 against the places others; exact"""
    g0 = grad(r0); x0, y0, C0 = r0
    p0 = (Fr(2 * x0 - y0, 2), Fr(y0, 2), Fr(C0, 2))                       # the middle; L_{r0}(p0) = 0
    assert L(r0, p0) == 0
    i = next(j for j in range(3) if g0[j] != 0); D = []
    for j in range(3):
        if j != i:
            d = [Fr(0)] * 3; d[j] = g0[i]; d[i] = -g0[j]; D.append(tuple(d))
    con = []                                                                 # a s + b t < c on the plane
    for r in others:
        g = grad(r)
        con.append((sum(g[j] * D[0][j] for j in range(3)), sum(g[j] * D[1][j] for j in range(3)), L(r, p0)))
    def point(s, t): return tuple(p0[j] + s * D[0][j] + t * D[1][j] for j in range(3))
    if all(c > 0 for a, b, c in con): return ('witness', p0)
    # largest margin: max eps with a s + b t + eps <= c for all, eps <= 1; the optimum is at a corner (three tight constraints)
    rows = [(a, b, Fr(1), c) for a, b, c in con] + [(Fr(0), Fr(0), Fr(1), Fr(1))]
    best = None
    for T in itertools.combinations(range(len(rows)), 3):
        sol = solve3([list(rows[j][:3]) for j in T], [rows[j][3] for j in T])
        if sol is None: continue
        s, t, eps = sol
        if eps <= 0 or (best is not None and eps <= best[2]): continue
        if all(a * s + b * t + eps <= c for a, b, _, c in rows): best = (s, t, eps)
    if best is not None:
        p = point(best[0], best[1])
        return ('witness', p)
    # no point: a certificate on at most three places (Helly in the plane)
    def lift(idx, lam):
        v = [sum(l * grad(others[j])[c] for j, l in zip(idx, lam)) for c in range(3)]
        m = -v[i] / g0[i]
        assert all(v[c] + m * g0[c] == 0 for c in range(3))
        const = sum(l * Q(others[j]) for j, l in zip(idx, lam)) + m * Q(r0)
        assert const <= 0 and all(l >= 0 for l in lam) and any(l > 0 for l in lam)
        return ('farkas', [(others[j], l) for j, l in zip(idx, lam)], m, const)
    n = len(con)
    for j in range(n):
        a, b, c = con[j]
        if a == 0 and b == 0 and c <= 0: return lift([j], [Fr(1)])
    for j, k in itertools.combinations(range(n), 2):
        a1, b1, c1 = con[j]; a2, b2, c2 = con[k]
        if a1 * b2 - a2 * b1 != 0: continue
        # parallel normals: l1 n1 + l2 n2 = 0 with l1, l2 > 0 needs opposite directions
        if a2 != 0: ratio = -a1 / a2
        elif b2 != 0: ratio = -b1 / b2
        else: continue
        if ratio <= 0: continue
        if c1 + ratio * c2 <= 0: return lift([j, k], [Fr(1), ratio])
    for j, k, l in itertools.combinations(range(n), 3):
        n1, n2, n3 = con[j][:2], con[k][:2], con[l][:2]
        dd = lambda p, q: p[0] * q[1] - p[1] * q[0]
        lam = [dd(n2, n3), dd(n3, n1), dd(n1, n2)]
        if all(x == 0 for x in lam): continue
        if all(x <= 0 for x in lam): lam = [-x for x in lam]
        if not all(x >= 0 for x in lam): continue
        if sum(x * con[m_][2] for x, m_ in zip(lam, (j, k, l))) <= 0:
            keep = [(m_, x) for x, m_ in zip(lam, (j, k, l)) if x != 0]
            return lift([m_ for m_, _ in keep], [x for _, x in keep])
    raise RuntimeError(f'no witness and no certificate for {r0}')

def name(par, s): return par + '_' + ''.join('t' if t else 'f' for t in s)
def lit(r): return '(' + ', '.join(str(v) for v in r) + ')'
def rat(q):
    q = Fr(q)
    if q.denominator == 1: return f'({q.numerator})' if q < 0 else str(q.numerator)
    return f'({q.numerator} / {q.denominator})'
def pred(par, s): return ('PL' if par == 'L' else 'PU') + ' ' + ' '.join('1' if t else '(-1)' for t in s)
def bools(s): return ' '.join('true' if t else 'false' for t in s)
PAIRS = 19; LAYERS = 6
HEAD = '''module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic
public import NeighbourRule.Window

@[expose] public section

/-!
# The neighbour rule, local case %(nm)s

%(what)s. The %(nK)d places of the atoms at squared distance at most `41` (`near_%(nm)s`); for each of the %(nN)d places of the
network a point of the plane between the atom and the place, strictly nearer to the atom than to every other place
(`wit_%(nm)s_*`); for each of the other %(nF)d places, at most three places whose inequalities, with the equation of the plane,
have no solution (`not_%(nm)s_*`). `local_%(nm)s`: the cells touch exactly at the places of the network.

This file is written by the script `nr_cert.py` of the study, which finds the points and the places in exact rational
arithmetic; every statement here is checked by Lean. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

'''
def lean_case(par, s, K, N, res):
    nm = name(par, s); P = pred(par, s); mk = 'PL_mk' if par == 'L' else 'PU_mk'; nb = ('nbrL ' if par == 'L' else 'nbrU ') + bools(s)
    sn = ['e (k - 2)', 'e (k - 1)', 'e k'] if par == 'L' else ['e (k - 1)', 'e k', 'e (k + 1)']
    what = ('A lower atom (layer `2k`)' if par == 'L' else 'An upper atom (layer `2k + 1`)') + ', Hägg signs ' + \
           ', '.join(f'`{a}` {"+" if t else "−"}' for a, t in zip(sn, s))
    o = [HEAD % dict(nm=nm, what=what, nK=len(K), nN=len(N), nF=len(K) - 1 - len(N))]
    alts = ' ∨\n    '.join(f'r = {lit(r)}' for r in K)
    pat19 = ' | '.join(['⟨rfl, rfl, h1, h2⟩'] * PAIRS); pat6 = ' | '.join(['⟨rfl, hd⟩'] * LAYERS)
    o.append(f'/-- The places of the atoms at squared distance at most `41`. -/\ntheorem near_{nm} (r : ℤ × ℤ × ℤ) (hP : {P} r) (hQ : Qf r ≤ 41) :\n    {alts} := by\n'
             f'  obtain ⟨x, y, C⟩ := r\n  rw [{mk}] at hP\n  rw [Qf_mk] at hQ\n'
             f'  rcases small_pairs hQ with {pat19} <;>\n    rcases hP with {pat6} <;>\n    first | (exfalso; omega) | simp\n\n')
    patK = ' | '.join(['rfl'] * len(K))
    wi = {}; fi = {}
    for idx, r0 in enumerate(K):
        if Q(r0) == 0: continue
        kind = res[r0]
        if kind[0] == 'witness':
            p = kind[1]; wi[r0] = f'wit_{nm}_{idx}'
            o.append(f'theorem wit_{nm}_{idx} : TouchN ({P}) {lit(r0)} := by\n'
                     f'  refine ⟨by simp, by rw [{mk}]; norm_num, by rw [Qf_mk]; norm_num, {rat(p[0])}, {rat(p[1])}, {rat(p[2])},\n'
                     f'    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩\n  intro r hP hQ h0 hne\n'
                     f'  rcases near_{nm} r hP hQ with {patK}\n'
                     f'  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)\n\n')
        else:
            _, bl, m, const = kind; fi[r0] = f'not_{nm}_{idx}'
            hs = ' '.join(f'h{j + 1}' for j in range(len(bl)))
            o.append(f'theorem not_{nm}_{idx} : ¬ TouchN ({P}) {lit(r0)} := by\n  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩\n')
            for j, (r, l) in enumerate(bl):
                o.append(f'  have h{j + 1} := hall {lit(r)} (by rw [{mk}]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)\n')
            o.append(f'  rw [Lf_mk] at h0 {hs}\n  push_cast at h0 {hs}\n  linarith\n\n')
    o.append(f'theorem nbr_{nm}_eq : {nb} =\n    [{", ".join(lit(r) for r in N)}] := rfl\n\n')
    o.append(f'/-- **The local case {nm}**: the cells touch exactly at the places of the network. -/\n'
             f'theorem local_{nm} (r : ℤ × ℤ × ℤ) : TouchN ({P}) r ↔ r ∈ {nb} := by\n  rw [nbr_{nm}_eq]\n  constructor\n'
             f'  · intro h\n    rcases near_{nm} r h.2.1 h.2.2.1 with {patK}\n')
    for r0 in K:
        if Q(r0) == 0: o.append('    · exact absurd rfl h.1\n')
        elif r0 in wi: o.append('    · simp\n')
        else: o.append(f'    · exact absurd h {fi[r0]}\n')
    o.append(f'  · intro h\n    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h\n    rcases h with {" | ".join(["rfl"] * len(N))}\n')
    for r0 in N: o.append(f'    · exact {wi[r0]}\n')
    o.append('\nend StackingGeometry\n')
    return ''.join(o)

RULE = '''module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic
public import NeighbourRule.Window
%(imports)s

@[expose] public section

/-!
# The sixteen local cases of the neighbour rule, together

`local_L`, `local_U`: for a lower / an upper atom and any three Hägg signs, the cells touch exactly at the places of the
network. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

theorem local_L (s1 s2 s3 : Bool) (r : ℤ × ℤ × ℤ) :
    TouchN (PL (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrL s1 s2 s3 := by
  cases s1 <;> cases s2 <;> cases s3
%(L)s

theorem local_U (s1 s2 s3 : Bool) (r : ℤ × ℤ × ℤ) :
    TouchN (PU (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrU s1 s2 s3 := by
  cases s1 <;> cases s2 <;> cases s3
%(U)s

end StackingGeometry
'''

def control_384(cases):
    """the 384 exact cells of cc_nbr_proof.py, recomputed; each compared with K and N of its local case"""
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'scripts'); sys.path.insert(0, here)
    import multiprocessing as mp
    jobs = [(s0, sgn, ''.join(l)) for s0 in range(3) for sgn in (1, -1) for l in itertools.product('ch', repeat=5)]
    with mp.get_context('fork').Pool(min(24, os.cpu_count() or 1)) as pool: R = [x for r in pool.map(one_window, jobs, chunksize=2) for x in r]
    ok = True; seen = set()
    for par, s, near, got, rmax2 in R:
        K, N, _ = cases[(par, s)]; seen.add((par, s))
        good = near == set(K) - {(0, 0, 0)} and got == set(N) and rmax2 < Fr(9, 16)
        ok &= good
    print(f'control: {len(jobs)} windows, {len(R)} exact cells; local cases met: {len(seen)} of {len(cases)}; '
          f'in every cell the atoms at squared distance <= 41 are K and the face atoms are N: {ok}')
    return ok and len(R) == 384 and len(seen) == len(cases)
def one_window(args):
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'scripts')
    g = {}; exec(open(os.path.join(here, 'atomcell_exact.py')).read().split('words = words_upto')[0], g)
    SITE, dot, sub, cell = g['SITE'], g['dot'], g['sub'], g['cell']
    site0, s0, letters = args
    p = {-3: site0}; s = s0; e = {}
    p[-2] = (p[-3] + s) % 3; e[-3] = s == 1
    for k in range(-2, 3):
        if letters[k + 2] == 'h': s = -s
        p[k + 1] = (p[k] + s) % 3; e[k] = s == 1
    def pos(k, i, j, up):
        x0, y0 = SITE[p[k]]; return (x0 + i + Fr(j, 2), y0 + Fr(j, 2), Fr(k, 3) + (Fr(1, 4) if up else 0))
    def place(d):                                     # frame of the exact cells -> place (x, y, C); 24 x squared length = Q
        U, V, W = d; r = (U + 3 * V, 3 * V - U, 12 * W)
        assert all(v.denominator == 1 for v in r); r = tuple(int(v) for v in r)
        assert 24 * dot(d, d) == Q(r); return r
    out = []
    for upper in (False, True):
        a = pos(0, 0, 0, upper); cand = []
        for kk in range(-3, 4):
            for i in range(-3, 4):
                for j in range(-3, 4):
                    for uu in (False, True):
                        q = pos(kk, i, j, uu)
                        if q != a and dot(sub(q, a), sub(q, a)) <= Fr(9, 4): cand.append(q)
        V, F, H = cell(a, cand)
        rmax2 = max(dot(x, x) for x in V)
        got = {place(H[idx][0]) for idx in F}
        near = {place(sub(q, a)) for q in cand if 24 * dot(sub(q, a), sub(q, a)) <= 41}
        sig = (e[-2], e[-1], e[0]) if not upper else (e[-1], e[0], e[1])
        out.append(('U' if upper else 'L', sig, near, got, rmax2))
    return out

if __name__ == '__main__':
    outdir = sys.argv[1]; os.makedirs(os.path.join(outdir, 'NeighbourRule'), exist_ok=True)
    cases = {}; ok = True; cert = {}; nineq = 0
    for par in 'LU':
        for s in itertools.product((True, False), repeat=3):
            K = places(par, s); N = nbr(par, s); res = {}
            assert K[0] == (0, 0, 0) and set(N) <= set(K) and len(set(N)) == len(N) == total(par, s)
            wmin = None; nw = nf = 0; sizes = []
            for r0 in K[1:]:
                others = [r for r in K[1:] if r != r0]
                res[r0] = a = analyse(r0, others)
                if a[0] == 'witness':
                    p = a[1]; margins = [L(r, p) for r in others]
                    assert L(r0, p) == 0 and all(m > 0 for m in margins) and rho2(p) <= Fr(41, 4)
                    wmin = min(margins) if wmin is None else min(wmin, min(margins)); nw += 1; nineq += len(others) + 2
                else:
                    nf += 1; sizes.append(len(a[1])); nineq += len(a[1]) + 1
            touch = {r for r in K[1:] if res[r][0] == 'witness'}
            good = touch == set(N); ok &= good; cases[(par, s)] = (K, N, res)
            print(f'case {name(par, s)}: {len(K) - 1} atoms at squared distance <= 41; network {len(N)}; witnesses {nw} (least margin {wmin}); '
                  f'certificates {nf} (places used: {sorted(set(sizes))}); touching = network: {good}', flush=True)
            cert[name(par, s)] = dict(K=K, N=N, witness={lit(r): [str(v) for v in res[r][1]] for r in K[1:] if res[r][0] == 'witness'},
                                      farkas={lit(r): dict(places=[lit(q) for q, _ in res[r][1]], multipliers=[str(l) for _, l in res[r][1]],
                                                           plane_multiplier=str(res[r][2]), constant=str(res[r][3]))
                                              for r in K[1:] if res[r][0] == 'farkas'})
            open(os.path.join(outdir, 'NeighbourRule', name(par, s) + '.lean'), 'w').write(lean_case(par, s, K, N, res))
    order = list(itertools.product((False, True), repeat=3))          # the order of `cases s1 <;> cases s2 <;> cases s3`
    txt = RULE % dict(imports='\n'.join(f'public import NeighbourRule.{name(par, s)}' for par in 'LU' for s in order),
                      L='\n'.join(f'  · exact local_{name("L", s)} r' for s in order), U='\n'.join(f'  · exact local_{name("U", s)} r' for s in order))
    open(os.path.join(outdir, 'NeighbourRule', 'Local.lean'), 'w').write(txt)
    json.dump(cert, open(os.path.join(outdir, 'nr_certs.json'), 'w'), indent=1)
    tot = sorted({len(c[1]) for c in cases.values()})
    print(f'{len(cases)} local cases; network sizes {tot} (must be 11, 13, 14, 16): {tot == [11, 13, 14, 16]}; elementary inequalities certified: {nineq}')
    ok &= tot == [11, 13, 14, 16] and len(cases) == 16
    if '--control' in sys.argv: ok &= control_384(cases)
    else: print('control of the 384 exact cells: NOT RUN (use --control)')
    print('FINAL ok (neighbour-rule certificates: exact, all local cases' + (', 384 cells compared)' if '--control' in sys.argv else '; no 384-cell control)')
          if ok else 'FINAL FAIL')
