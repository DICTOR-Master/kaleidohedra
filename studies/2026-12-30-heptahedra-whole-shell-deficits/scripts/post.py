# Post-processing of the whole-shell deficits (30 Dec 2026, with Claude (Anthropic)); the 20 Dec post.py, reading the ring files
# results/ring_whole_<solid>_<n>.json of whole_deficits.py.
# 1. Exact forms: every deficit is 360° minus a sum of face angles, each a rational number of degrees or ± arccos √c with c in Q(√5)
#    ("atoms"). Integer relations between the atoms of a solid are found with PSLQ at 40 digits and checked to 1e-30; each deficit is
#    written in a basis of independent atoms. The total of all deficits of a ring, reduced the same way, must be exactly 360° × chi
#    (rational part 360 chi, every basis coefficient 0).
# 2. Per solid, ring and reading: corners, spikes / pits / flat (deficit sign), convex / dimple / saddle (fold kinds), distinct deficits,
#    new values, smallest |deficit|, chi, tunnels. Writes results/summary.txt and results/table.json.
# 3. Candidate sequences per shell (corners, spikes, pits, convex, dimple, saddle, tunnels, distinct values): the quadratic through
#    n = 0, 1, 2 (exact rationals) tested on every further computed shell; a pass is a FIT, NOT PROVED. Writes results/sequences.json.
# Usage: python3 post.py NMAX_D NMAX_I NMAX_C NMAX_T NMAX_O
import json, math, sys
from fractions import Fraction as Fr
import mpmath
mpmath.mp.dps = 40
ORDER = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
NMAX = dict(zip(ORDER, map(int, sys.argv[1:6])))
S5 = mpmath.sqrt(5)
def c2val(key):
    a, b = key.split('|'); return mpmath.mpf(Fr(a).numerator) / Fr(a).denominator + mpmath.mpf(Fr(b).numerator) / Fr(b).denominator * S5
def atom_deg(key): return mpmath.degrees(mpmath.acos(mpmath.sqrt(c2val(key))))
def isq(fr):
    n, d = fr.numerator, fr.denominator; rn, rd = math.isqrt(n), math.isqrt(d)
    return (rn * rn == n and rd * rd == d), Fr(rn, rd)
def atom_label(key):
    a, b = key.split('|'); a, b = Fr(a), Fr(b)
    if b == 0:
        sq, r = isq(a)
        return f"arccos({r})" if sq else f"arccos √({a})"
    return f"arccos √({a}{'+' if b > 0 else '−'}{abs(b)}√5)"
def complexity(key):
    a, b = key.split('|'); a, b = Fr(a), Fr(b); return (b != 0, a.denominator + b.denominator, key)
def fmt_fr(x): return str(x) if x.denominator == 1 else f"{x.numerator}/{x.denominator}"
def form(r, coeffs, names):
    parts = [] if r == 0 else [f"{fmt_fr(r)}°"]
    for k, v in coeffs:
        if v == 0: continue
        s = names[k]; c = '' if abs(v) == 1 else fmt_fr(abs(v)) + '·'
        parts.append(('− ' if v < 0 else ('+ ' if parts else '')) + c + s)
    return ' '.join(parts) if parts else '0°'
def parse_ef(ef):
    # json of (str rational, tuple of (key, coeff)) written with default=str: either a list or its string form
    if isinstance(ef, str): ef = eval(ef)
    return str(ef[0]), [tuple(x) for x in ef[1]]
def quad_fit(seq, start=0):
    """exact quadratic through n = start, start+1, start+2; returns (a, b, c) of a n^2 + b n + c and the list of n where it fails."""
    xs = list(range(start, start + 3)); ys = [Fr(seq[x]) for x in xs]
    # Lagrange -> coefficients
    a = b = c = Fr(0)
    for i, xi in enumerate(xs):
        others = [x for x in xs if x != xi]; den = Fr((xi - others[0]) * (xi - others[1]))
        a += ys[i] / den; b += -ys[i] * (others[0] + others[1]) / den; c += ys[i] * others[0] * others[1] / den
    fails = [n for n in range(start, len(seq)) if a * n * n + b * n + c != seq[n]]
    return (a, b, c), fails
def poly_str(a, b, c):
    t = []
    for co, mon in ((a, 'n²'), (b, 'n'), (c, '')):
        if co == 0: continue
        s = fmt_fr(abs(co)); s = (s if (s != '1' or not mon) else '') + mon
        t.append(('− ' if co < 0 else ('+ ' if t else '')) + s)
    return ' '.join(t) if t else '0'
out_lines = []; table = {}; seqs = {}; allok = True
for nm in ORDER:
    rings = [json.load(open(f'../results/ring_whole_{nm}_{n}.json')) for n in range(NMAX[nm] + 1)]
    atoms = set()
    for r in rings:
        for m in ('closed', 'open'):
            for d in r[m]['distinct']:
                for ef in d['exact_forms']:
                    for k, v in parse_ef(ef)[1]: atoms.add(k)
    basis, expr = [], {}
    for k in sorted(atoms, key=complexity):
        x = atom_deg(k); vec = [x] + [atom_deg(b) for b in basis] + [mpmath.mpf(1)]
        rel = mpmath.pslq(vec, maxcoeff=10 ** 4, maxsteps=10 ** 6)
        if rel and rel[0] != 0:
            c0 = rel[0]; e = {'r': Fr(-rel[-1], c0)}; e.update({b: Fr(-rel[i + 1], c0) for i, b in enumerate(basis)})
            chk = x - (mpmath.mpf(e['r'].numerator) / e['r'].denominator + sum(mpmath.mpf(e[b].numerator) / e[b].denominator * atom_deg(b) for b in basis))
            assert abs(chk) < mpmath.mpf(10) ** -30, (k, chk)
            expr[k] = e
        else:
            basis.append(k); expr[k] = {'r': Fr(0), k: Fr(1)}
    greek = 'αβγδεζηθικλμ'
    names = {b: greek[i] for i, b in enumerate(basis)}
    rels = []
    for k in sorted(atoms, key=complexity):
        if k in basis: continue
        e = expr[k]; rels.append(f"{atom_label(k)} = {form(e['r'], [(b, e.get(b, 0)) for b in basis], names)}")
    def reduce(r0, lst):
        r = Fr(r0); co = {b: Fr(0) for b in basis}
        for k, v in lst:
            e = expr[k]; r += v * e['r']
            for b in basis: co[b] += v * e.get(b, 0)
        return r, co
    N = rings[0]['pieces_per_shell'][0]
    T = {'basis': {names[b]: {'label': atom_label(b), 'deg': float(atom_deg(b))} for b in basis}, 'relations': rels, 'rings': [],
         'core_sr': rings[0]['core_solid_angles_sr'], 'core_sum_sr': rings[0]['core_sum_sr'], 'pieces': [r['pieces_per_shell'][-1] for r in rings], 'N': N}
    out_lines.append(f"== {nm} ==  pieces per whole shell {T['pieces']} (= {N}(n+1)²); turned shapes new: {rings[0]['turned_shapes_new']}")
    out_lines.append("  basis: " + '; '.join(f"{names[b]} = {atom_label(b)} = {float(atom_deg(b)):.10f}°" for b in basis))
    for x in rels: out_lines.append("  relation (PSLQ, checked to 1e-30): " + x)
    out_lines.append(f"  core: {N} pieces at the centre, each solid angle 4π/{N} = {T['core_sr'][0]:.12f} sr = {Fr(720, N)}° in the 720° measure; sum {T['core_sum_sr']:.12f} (4π = {4 * math.pi:.12f})")
    allok &= abs(T['core_sum_sr'] - 4 * math.pi) < 1e-12
    seen = {'closed': set(), 'open': set()}
    for r in rings:
        row = {'n': r['n'], 'pieces': r['pieces']}
        for m in ('closed', 'open'):
            s = r[m]; dl = []
            for d in s['distinct']:
                fs = []
                for ef in d['exact_forms']:
                    r0, lst = parse_ef(ef); rr, co = reduce(r0, lst); fs.append(form(rr, [(b, co[b]) for b in basis], names))
                fs = sorted(set(fs)); assert len(fs) == 1, (nm, r['n'], m, fs)
                dl.append({'deg': d['deg'], 'count': d['count'], 'exact': fs[0], 'sign': d['sign'], 'shapes': d['shapes']})
            vals = {round(d['deg'], 9) for d in dl}; new = sorted(vals - seen[m]); gone = sorted(seen[m] - vals); seen[m] |= vals
            # exact total: reduced rational part = 360 chi, all basis coefficients 0
            te = s['total_deficit_exact']; te = eval(te) if isinstance(te, str) else te
            rr, co = reduce(te[0], [tuple(x) for x in te[1]])
            exact_ok = rr == 360 * s['chi'] and all(v == 0 for v in co.values())
            tunnels = sum(c['g'] for c in s['components'])
            ok = (exact_ok and s['descartes_integer_ok'] and s['descartes_err'] < 1e-25 and s['unpaired_halfedges'] == 0 and s['open_cycles'] == 0
                  and len(s['components']) == 1 and s['components'][0]['kind'] == 'outer' and s['chi'] == 2 - 2 * tunnels)
            allok &= ok
            row[m] = {k: s[k] for k in ('corners', 'spikes', 'pits', 'flat', 'convex', 'concave', 'saddle', 'chi', 'min_abs', 'descartes_err', 'total_deficit_num',
                                        'nonmanifold_halfedges', 'unpaired_halfedges', 'open_cycles')}
            row[m].update({'components': len(s['components']), 'kinds': [c['kind'] for c in s['components']], 'tunnels': tunnels, 'distinct': dl,
                           'new_values': new, 'values_gone': gone, 'total_exact_reduced': form(rr, [(b, co[b]) for b in basis], names), 'checks_ok': ok})
            out_lines.append(f"  n={r['n']} {m:6s}: pieces {r['pieces']}; corners {s['corners']} (spikes {s['spikes']}, pits {s['pits']}, flat {s['flat']}; convex {s['convex']}, "
                             f"dimple {s['concave']}, saddle {s['saddle']}); chi {s['chi']} tunnels {tunnels} comps {[c['kind'] for c in s['components']]}; "
                             f"total = {row[m]['total_exact_reduced']} exactly (= 360·chi: {exact_ok}; float err {s['descartes_err']:.0e}); non-manifold half-edges "
                             f"{s['nonmanifold_halfedges']}; min|def| {s['min_abs']:.6f}°; distinct {len(dl)}; new values {new}; gone {gone}; checks {'ok' if ok else 'FAIL'}")
            for d in dl: out_lines.append(f"       {d['deg']:12.6f}° ×{d['count']:<5d} {d['sign']:5s} {d['shapes']}  = {d['exact']}")
        T['rings'].append(row)
    table[nm] = T
    # sequences
    sq = {}
    for key, get in (('corners', lambda x: x['corners']), ('spikes', lambda x: x['spikes']), ('pits', lambda x: x['pits']), ('convex', lambda x: x['convex']),
                     ('dimple', lambda x: x['concave']), ('saddle', lambda x: x['saddle']), ('tunnels', lambda x: x['tunnels']),
                     ('distinct', lambda x: len(x['distinct']))):
        for m in ('closed', 'open'):
            seq = [int(get(row[m])) for row in T['rings']]
            fit, fails = quad_fit(seq, 0); start = 0
            if fails: fit, fails = quad_fit(seq, 1); start = 1
            sq[f'{key}_{m}'] = {'terms': seq, 'quadratic': [str(x) for x in fit], 'formula': poly_str(*fit), 'from_n': start,
                                'checked_on_n': list(range(start + 3, len(seq))), 'fails': fails,
                                'status': ('fit, not proved' if not fails and len(seq) > start + 3 else 'no quadratic fit')}
    seqs[nm] = sq
    out_lines.append("  sequences (closed; quadratic through the first three terms, tested on the rest = fit, not proved):")
    for k, v in sq.items():
        if k.endswith('_closed'): out_lines.append(f"    {k[:-7]:8s} {v['terms']}  {v['formula']} (from n = {v['from_n']}; {v['status']}; fails {v['fails']})")
    same = all(sq[f'{k}_closed']['terms'] == sq[f'{k}_open']['terms'] for k in ('corners', 'spikes', 'pits', 'tunnels', 'distinct'))
    out_lines.append(f"  opened reading = closed reading in every count: {same}")
open('../results/summary.txt', 'w').write('\n'.join(out_lines) + '\n')
json.dump(table, open('../results/table.json', 'w'), indent=1)
json.dump(seqs, open('../results/sequences.json', 'w'), indent=1)
print('\n'.join(l for l in out_lines if not l.startswith('       ')))
print('FINAL ok' if allok else 'FINAL FAIL')
