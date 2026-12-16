"""7-V own type 5, labellings (0,1), (0,3), (0,4): CERTIFICATE, stages B and C (ball arithmetic with proven enclosures, python-flint
arb/acb; input cert_<m><k>.json of incl_sown5_certA.py). Purpose: prove that no convex member (b1, b2) of the family has a real
(q, r), r > q^2, solving the four type-5 conditions.
Stage B (completeness). Every common real zero of l1, l2 is a common zero of a pair (f_i, g_j) of their irreducible factors, and its
  b1 is a real root of e_ij = Res_b2(f_i, g_j). For each irreducible factor of each e_ij: all complex roots in isolating balls
  (fmpz_poly.complex_roots, certified); a root is dropped only if its ball misses the real axis or lies in b1 <= 0 (no convex
  pentagon there: convex needs b1 + b2 > 0 > b1 + 3 b2). For each kept ball U the segment b2 in [-U, -U/3] (outside it a cross
  product is <= 0) is bisected; a piece is DISCARDED only on a proof: a cross product certified < 0, or f_i(U, piece) or
  g_j(U, piece) certified nonzero (Taylor form about the midpoint, ball coefficients). Pieces narrower than 2^-MINW that survive are
  the candidate boxes (touching pieces merged). So every convex common real zero lies in a candidate box; no existence claim needed.
Stage C (no solution at a box). A real solution (q, r), r > q^2 >= 0, at a member has A_ij(r) = 0 for the five pairs ij of stage A.
  Over the box (U, V) one of them (the base: the first of A_01, A_02, A_03, A_12, A_13 whose leading coefficient in r is certified
  nonzero and whose roots are isolated by acb_poly.roots with ball coefficients) has all its complex roots enclosed; r lies in one
  enclosure. Each enclosure is refuted by: its ball misses the real axis; or another A_ij is certified nonzero on it; or r <= 0
  certified; or at the q-level: all roots q of some F_k(., r) enclosed and at each some other F_n certified nonzero (or q non-real).
  A box with an enclosure not refuted for every possible base is reported OPEN.
Exact steps at rational points: for a box whose b1 is the root of a LINEAR eliminant factor (b1 = u0 rational, exact), with v0 the
  simplest rational in V, exact rational arithmetic checks f_i(u0, v0) = 0, divides f_i(u0, b2) by (b2 - v0)^m and certifies the
  quotient nonzero on V; so (u0, v0) is the only zero in the box. Then (a) if convexity was undecided: a cross product is exactly 0
  or negative there, not a convex pentagon; (b) if stage C is OPEN: the four conditions are solved exactly at (u0, v0) (exact_point).
PREC, MINW from the environment (defaults 1000 bits, 2^-200) for a rerun at another precision.
With Claude (Anthropic). Usage: incl_sown5_certB.py m,k [workers]"""
import sys, json, time, re, ast, itertools, multiprocessing as mp
from fractions import Fraction
import flint
from flint import arb, acb, arb_poly, acb_poly, fmpz_poly
import os
PREC, MINW = int(os.environ.get('PREC', '1000')), int(os.environ.get('MINW', '200'))
flint.ctx.prec = PREC
lab = sys.argv[1].replace(',', ''); W = int(sys.argv[2]) if len(sys.argv) > 2 else 20
D = json.load(open(f'cert_{lab}.json'))
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
def fr(x): return arb(flint.fmpq(x.numerator, x.denominator))        # exact rational -> ball (rounded outward at PREC)
def upoly(d, var, vals):
    """the polynomial d (list of [exponents (q, r, b1, b2), coefficient]) as a list of coefficients in variable index var, the
    other variables replaced by the balls vals[index]"""
    deg = max(m[var] for m, c in d); out = [arb(0)] * (deg + 1) if all(isinstance(v, arb) for v in vals.values()) else [acb(0)] * (deg + 1)
    pw = {k: [v**0] for k, v in vals.items()}
    for m, c in d:
        t = int(c)
        term = None
        for k, v in vals.items():
            while len(pw[k]) <= m[k]: pw[k].append(pw[k][-1] * v)
            term = pw[k][m[k]] if term is None else term * pw[k][m[k]]
        assert all(m[k] == 0 for k in range(4) if k != var and k not in vals)
        out[m[var]] = out[m[var]] + (term * t if term is not None else t)
    return out
def certainly_nonzero(x): return not x.contains(0)
def may_be_real(z): return z.imag.contains(0)
def stageC(U, V):
    """returns (verdict, text): verdict 'none' (no real solution with r > 0, proved) or 'OPEN'"""
    vals = {2: acb(U), 3: acb(V)}
    A = {k: acb_poly(upoly(a, 1, vals)) for k, a in D['A'].items()}
    log = []
    for base in ('01', '02', '03', '12', '13'):
        cf = A[base].coeffs()
        if not cf or not certainly_nonzero(cf[-1]): log.append(f'A_{base}: leading coefficient not certified nonzero'); continue
        try: rts = A[base].roots()
        except Exception as e: log.append(f'A_{base}: roots not isolated'); continue
        assert len(rts) == len(cf) - 1
        notes = []; verdict = 'none'; strong = True
        for z in rts:
            if not may_be_real(z): notes.append('r non-real'); continue
            kill = [k for k, p in A.items() if k != base and certainly_nonzero(p(z))]
            zs = z.real.str(10, radius=False)
            if kill: notes.append(f'r={zs}: A_{",".join(kill)} nonzero'); continue
            strong = False
            if z.real <= 0: notes.append(f'r={zs}: r <= 0'); continue
            done = False                                   # q-level: q is a root of some F_k(., r) with certified leading coefficient
            Fq = [acb_poly(upoly(f, 0, {1: z, 2: acb(U), 3: acb(V)})) for f in D['F']]
            for k in range(4):
                ck = Fq[k].coeffs()
                if not ck or not certainly_nonzero(ck[-1]): continue
                try: qs = Fq[k].roots()
                except Exception: continue
                if all((not may_be_real(x)) or any(certainly_nonzero(p(x)) for n, p in enumerate(Fq) if n != k) for x in qs):
                    notes.append(f'r={zs}: refuted at the q-level (roots q of F_{k})'); done = True; break
            if not done: notes.append(f'r={zs}: NOT REFUTED'); verdict = 'OPEN'
        txt = f'base A_{base} (degree {len(cf) - 1}): ' + '; '.join(f'{n} x {t}' if n > 1 else t for t, n in ((t, notes.count(t)) for t in dict.fromkeys(notes)))
        if verdict == 'none': return 'none', ('; '.join(log) + ' | ' if log else '') + txt + (' [no real r at all with the five A_ij zero]' if strong else '')
        log.append(txt)
    return 'OPEN', '; '.join(log)
def taylor_nonzero(P, mid, rad):
    S = P(arb_poly([mid, 1]))                     # P(mid + t), exact composition in ball arithmetic
    return certainly_nonzero(S(arb(0, rad)))
def unique_zero(ph, f, lo, hi, V):
    """b1 = u0 rational exactly (root of the linear factor ph); v0 the simplest rational in [lo, hi]. Returns (u0, v0) if exact
    rational arithmetic proves that (u0, v0) is the ONLY zero of f_i(u0, .) in the box (f_i(u0, b2) = (b2 - v0)^m * h(b2), m >= 1,
    h certified nonzero on V), else None"""
    c0, c1 = [int(x) for x in ph.coeffs()]; u0 = Fraction(-c0, c1)
    v0 = ((lo + hi) / 2).limit_denominator(10**6)
    if not (lo <= v0 <= hi): return None
    deg = max(m[3] for m, c in f); cf = [Fraction(0)] * (deg + 1)        # f(u0, b2) exactly
    for m, c in f: cf[m[3]] += int(c) * u0**m[2]
    mult = 0
    while len(cf) >= 2:                                                   # divide by (b2 - v0) while exact (Horner)
        qd = [Fraction(0)] * (len(cf) - 1); acc = Fraction(0)
        for k in range(len(cf) - 1, 0, -1): acc = cf[k] + acc * v0; qd[k - 1] = acc
        if cf[0] + acc * v0 != 0: break
        cf = qd; mult += 1
    if mult == 0 or not certainly_nonzero(arb_poly([fr(x) for x in cf])(V)): return None
    return u0, v0
def exact_boundary(uv):
    u0, v0 = uv
    cs = [u0 + v0, u0 * u0 - u0 + 3 * v0 * v0 + 3 * v0 + 1, u0 * u0 - u0 + 3 * v0 * v0 + v0, -u0 - 3 * v0]
    if any(c <= 0 for c in cs): return f'not convex (exact): the only zero in the box is ({u0}, {v0}), cross products x2 = {[str(c) for c in cs]}'
    return 'BORDERLINE'
def exact_point(uv):
    """exact solve of the four conditions at the rational member (u0, v0) (sympy, Groebner bases over Q). Proves, if it returns
    'untilted only': every complex solution has q (r + 1) = 0 (the ideal with s q (r + 1) - 1 added is {1}); so a real solution
    with r > 0 has q = 0; and the gcd of the F_k(0, r) has only the factors r + 1 and r^2 - 3: r = sqrt 3, the untilted shape
    (the family is written in coordinates where S = diag(1, sqrt 3) gives Goldberg's own pentagon; incl_cad2.FAMS[5], RID)."""
    import sympy as sp
    q, r, s = sp.symbols('q r s'); u0, v0 = [sp.Rational(x.numerator, x.denominator) for x in uv]
    F = [sp.expand(sum(int(c) * q**m[0] * r**m[1] * u0**m[2] * v0**m[3] for m, c in f)) for f in D['F']]
    G = sp.groebner([f for f in F if f != 0] + [s * q * (r + 1) - 1], s, q, r, order='grevlex')
    if list(G.exprs) != [1]: return 'OPEN', f'exact solve at ({u0}, {v0}): solutions with q (r + 1) != 0 exist: {str(G.exprs)[:200]}'
    g = 0
    for f in F: g = sp.gcd(g, sp.expand(f.subs(q, 0)))
    fl = [sp.expand(h) for h, k in sp.factor_list(g)[1]]
    if g == 0 or not all(h in (r + 1, r**2 - 3) for h in fl): return 'OPEN', f'exact solve at ({u0}, {v0}): q = 0 forced, gcd of F_k(0, r) = {sp.factor(g)}'
    if r**2 - 3 not in fl: return 'none', f'exact solve at ({u0}, {v0}): q = 0 forced, F_k(0, r) share only {sp.factor(g)}: no real solution with r > 0'
    return 'untilted only', f'exact solve at the rational member ({u0}, {v0}): every solution has q (r + 1) = 0, and gcd_k F_k(0, r) = {sp.factor(g)}: the only real solution with r > q^2 is (q, r) = (0, sqrt 3), the UNTILTED pentagon itself'
def work(task):
    pi, fi = task; P = D['pairs'][pi]; out = []; stats = {'roots': 0, 'real': 0, 'pos': 0, 'maxrad': 0.0, 'pieces': 0}
    ph = fmpz_poly([int(x) for x in P['factors'][fi]])
    f, g = D['fac'][0][P['i']], D['fac'][1][P['j']]
    for z, mult in ph.complex_roots():
        stats['roots'] += 1
        if not may_be_real(z): continue
        stats['real'] += 1; U = z.real
        if U <= 0: continue
        stats['pos'] += 1; stats['maxrad'] = max(stats['maxrad'], float(U.rad()))
        Pf, Pg = arb_poly(upoly(f, 3, {2: U})), arb_poly(upoly(g, 3, {2: U}))
        # start segment [lo, hi] (exact dyadic rationals) containing [-U, -U/3]
        a = (-U).lower(); b = (-U / 3).upper()
        lo = Fraction(int((a * 2**20).floor().unique_fmpz()) - 1, 2**20); hi = Fraction(int((b * 2**20).ceil().unique_fmpz()) + 1, 2**20)
        stack = [(lo, hi)]; keep = []
        while stack:
            lo, hi = stack.pop(); stats['pieces'] += 1
            mid = fr((lo + hi) / 2); rad = fr((hi - lo) / 2); Vb = mid + arb(0, rad)
            c1 = U + Vb; c3 = U * U - U + 3 * Vb * Vb + Vb; c4 = -U - 3 * Vb; c2 = c3 + 2 * Vb + 1
            if c1 < 0 or c2 < 0 or c3 < 0 or c4 < 0: continue
            if taylor_nonzero(Pf, mid, rad) or taylor_nonzero(Pg, mid, rad): continue
            if hi - lo < Fraction(1, 2**MINW): keep.append((lo, hi)); continue
            m = (lo + hi) / 2; stack.append((lo, m)); stack.append((m, hi))
        keep.sort(); merged = []
        for lo, hi in keep:
            if merged and lo <= merged[-1][1]: merged[-1] = (merged[-1][0], max(hi, merged[-1][1]))
            else: merged.append((lo, hi))
        for lo, hi in merged:
            V = fr((lo + hi) / 2) + arb(0, fr((hi - lo) / 2))
            cs = [U + V, U * U - U + 3 * V * V + 3 * V + 1, U * U - U + 3 * V * V + V, -U - 3 * V]
            conv = 'convex' if all(c > 0 for c in cs) else 'BORDERLINE'
            uv = unique_zero(ph, f, lo, hi, V) if ph.degree() == 1 else None
            if conv == 'BORDERLINE' and uv: conv = exact_boundary(uv)
            verdict, text = ('none', 'not a convex pentagon (exact)') if conv.startswith('not convex') else stageC(U, V)
            if verdict == 'OPEN' and uv:
                v2, t2 = exact_point(uv); verdict, text = v2, t2 + ' || ball arithmetic before the exact step: ' + text
            um, ue = U.mid().man_exp(); rm, re_ = arb(U.rad()).upper().man_exp()
            out.append({'pair': (P['i'], P['j']), 'deg': int(ph.degree()), 'U': (int(um), int(ue), int(rm), int(re_)), 'V': (str(lo), str(hi)),
                        'us': U.str(30, radius=False), 'vs': V.str(30, radius=False), 'conv': conv, 'verdict': verdict, 'text': text})
    return task, stats, out
def ball(c):
    U = arb(c['U'][0]) * arb(2)**c['U'][1] + arb(0, arb(c['U'][2]) * arb(2)**c['U'][3])
    lo, hi = Fraction(c['V'][0]), Fraction(c['V'][1]); return U, fr((lo + hi) / 2) + arb(0, fr((hi - lo) / 2))
if __name__ == '__main__':
    tasks = [(pi, fi) for pi, P in enumerate(D['pairs']) for fi in range(len(P['factors']))]
    tasks.sort(key=lambda t: -len(D['pairs'][t[0]]['factors'][t[1]]))
    pr(f'labelling {lab}: {len(D["pairs"])} pairs (f_i, g_j), {len(tasks)} irreducible eliminant factors, degrees up to {len(D["pairs"][tasks[0][0]]["factors"][tasks[0][1]]) - 1}; precision {PREC} bits, final b2 width < 2^-{MINW}')
    tot = {'roots': 0, 'real': 0, 'pos': 0, 'pieces': 0}; maxrad = 0.0; cands = []
    with mp.Pool(W) as pool:
        for task, st, out in pool.imap_unordered(work, tasks, chunksize=1):
            for k in tot: tot[k] += st[k]
            maxrad = max(maxrad, st['maxrad']); cands += out
    pr(f'stage B: eliminant roots {tot["roots"]} (with repeats over pairs), balls meeting the real axis {tot["real"]}, of these not in b1 <= 0: {tot["pos"]} (largest b1 radius {maxrad:.2e}); b2 pieces examined {tot["pieces"]}; candidate boxes {len(cands)}')
    # distinct boxes: two boxes are one candidate if their balls overlap in both coordinates
    groups = []
    for c in cands:
        U, V = ball(c)
        for gI in groups:
            if gI[0][0].overlaps(U) and gI[0][1].overlaps(V): gI[1].append(c); break
        else: groups.append([(U, V), [c]])
    groups.sort(key=lambda gI: float(gI[0][0].mid()))
    nb = sum(1 for gI in groups if any(c['conv'] == 'BORDERLINE' for c in gI[1])); no = sum(1 for gI in groups if any(c['verdict'] == 'OPEN' for c in gI[1])); nu = sum(1 for gI in groups if any(c['verdict'] == 'untilted only' for c in gI[1]))
    nx = sum(1 for gI in groups if all(c['conv'].startswith('not convex') for c in gI[1])); ncv = sum(1 for gI in groups if all(c['conv'] == 'convex' for c in gI[1]))
    pr(f'distinct candidate boxes: {len(groups)}; certified convex {ncv}, proved not convex (exact boundary point) {nx}, undecided {nb}; stage C: no real solution with r > 0 proved at {len(groups) - no - nx - nu} boxes, only the untilted (q, r) = (0, sqrt 3) at {nu}, OPEN {no}')
    for n, gI in enumerate(groups):
        c = gI[1][0]
        print(f'  #{n+1:2d} b1={c["us"]} b2={c["vs"]} {"/".join(sorted({x["conv"][:60] for x in gI[1]}))}; from {len(gI[1])} (pair, root); {"/".join(sorted({x["verdict"] for x in gI[1]}))}: {c["text"]}', flush=True)
    # comparison with the survey's candidate list (not part of the proof)
    sf = 'c01.out' if lab == '01' else f'l{lab}/c.out'
    try:
        txt = open(sf).read(); sv = ast.literal_eval(txt[txt.index('CONVEX CANDIDATES:') + 18:].split('\n')[0].strip())
        hit = set(); miss = 0
        for u, v in sv:
            k = [n for n, gI in enumerate(groups) if abs(float(gI[0][0].mid()) - float(u)) < 1e-12 and abs(float(gI[0][1].mid()) - float(v)) < 1e-12]
            hit |= set(k); miss += not k
        pr(f'survey list {sf}: {len(sv)} entries, {miss} not in a certified box; certified boxes not in the survey list: {len(groups) - len(hit)}')
    except Exception as e: pr('survey comparison skipped:', e)
    okall = no == 0 and nb == 0
    print(f'CERTIFICATE {lab}: ' + ((f'COMPLETE: no convex member has a real solution (q, r), r > q^2, of the four conditions other than the untilted (0, sqrt 3)' + (f' (which occurs at {nu} member)' if nu else ' (and none has the untilted one either: no real solution at all)')) if okall else 'NOT COMPLETE (see borderline / OPEN boxes)'), flush=True)
