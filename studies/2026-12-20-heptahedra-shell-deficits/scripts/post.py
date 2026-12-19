# Post-processing of the shell deficits (20 Dec 2026, with Claude (Anthropic)): reads results/deficits_<solid>.json.
# 1. Exact forms: every deficit is 360° minus a sum of face angles, each a rational number of degrees or ± arccos √c with c in Q(√5)
#    ("atoms"). Integer relations between the atoms of a solid (e.g. arccos(1/3) = 2 arccos √(2/3)) are found with PSLQ at 40 digits
#    and checked to 1e-30; each deficit is then written in a basis of independent atoms.
# 2. Per solid, ring and reading: corners, spikes / pits / flat (deficit sign), convex / concave / saddle (fold kinds), distinct
#    deficits, smallest |deficit|, chi, genus. Writes results/summary.txt and results/table.json.
import json, math, sys
from fractions import Fraction as Fr
import mpmath
mpmath.mp.dps = 40
ORDER = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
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
def fmt_fr(x):
    return str(x) if x.denominator == 1 else f"{x.numerator}/{x.denominator}"
def form(r, coeffs, names):
    parts = [] if r == 0 else [f"{fmt_fr(r)}°"]
    for k, v in coeffs:
        if v == 0: continue
        s = names[k]; c = '' if abs(v) == 1 else fmt_fr(abs(v)) + '·'
        parts.append(('− ' if v < 0 else ('+ ' if parts else '')) + c + s)
    return ' '.join(parts) if parts else '0°'
out_lines = []; table = {}
for nm in ORDER:
    R = json.load(open(f'../results/deficits_{nm}.json'))
    atoms = set()
    for r in R['rings']:
        for m in ('closed', 'open'):
            for d in r[m]['distinct']:
                for ef in d['exact_forms']:
                    for k, v in ef[1]: atoms.add(k)
    # basis by PSLQ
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
    def reduce(ef):
        r = Fr(ef[0]); co = {b: Fr(0) for b in basis}
        for k, v in ef[1]:
            e = expr[k]; r += v * e['r']
            for b in basis: co[b] += v * e.get(b, 0)
        return r, co
    T = {'basis': {names[b]: {'label': atom_label(b), 'deg': float(atom_deg(b))} for b in basis}, 'relations': rels, 'rings': [],
         'core_sr': R['core_solid_angles_sr'], 'pieces': R['pieces_per_layer']}
    out_lines.append(f"== {nm} ==  pieces per layer {R['pieces_per_layer']}")
    out_lines.append("  basis: " + '; '.join(f"{names[b]} = {atom_label(b)} = {float(atom_deg(b)):.10f}°" for b in basis))
    for x in rels: out_lines.append("  relation (PSLQ, checked to 1e-30): " + x)
    N = R['pieces_per_layer'][0]
    out_lines.append(f"  core: {N} pieces at the centre, each solid angle 4π/{N} = {R['core_solid_angles_sr'][0]:.12f} sr = {Fr(720, N)}° in the 720° measure")
    seen = {'closed': set(), 'open': set()}
    for r in R['rings']:
        row = {'n': r['n'], 'pieces': r['pieces']}
        for m in ('closed', 'open'):
            s = r[m]; dl = []
            for d in s['distinct']:
                fs = []
                for ef in d['exact_forms']:
                    rr, co = reduce((ef[0], [tuple(x) for x in ef[1]])); fs.append(form(rr, [(b, co[b]) for b in basis], names))
                fs = sorted(set(fs)); assert len(fs) == 1, (nm, r['n'], m, fs)
                dl.append({'deg': d['deg'], 'count': d['count'], 'exact': fs[0], 'sign': d['sign'], 'shapes': d['shapes']})
            vals = {round(d['deg'], 9) for d in dl}; new = sorted(vals - seen[m]); seen[m] |= vals
            g = [c['g'] for c in s['components']]
            row[m] = {k: s[k] for k in ('corners', 'spikes', 'pits', 'flat', 'convex', 'concave', 'saddle', 'chi', 'min_abs', 'descartes_err', 'total_deficit_num')}
            row[m].update({'components': len(s['components']), 'kinds': [c['kind'] for c in s['components']], 'genus': g, 'distinct': dl, 'new_values': new})
            out_lines.append(f"  n={r['n']} {m:6s}: corners {s['corners']} (spikes {s['spikes']}, pits {s['pits']}, flat {s['flat']}; convex {s['convex']}, concave {s['concave']}, saddle {s['saddle']}); "
                             f"chi {s['chi']} genus {g} comps {[c['kind'] for c in s['components']]}; total {s['total_deficit_num']:.6f} = 360·chi (err {s['descartes_err']:.0e}); "
                             f"min|def| {s['min_abs']:.6f}°; distinct {len(dl)}; new values {new}")
            for d in dl: out_lines.append(f"       {d['deg']:12.6f}° ×{d['count']:<5d} {d['sign']:5s} {d['shapes']}  = {d['exact']}")
        T['rings'].append(row)
    table[nm] = T
open('../results/summary.txt', 'w').write('\n'.join(out_lines) + '\n')
json.dump(table, open('../results/table.json', 'w'), indent=1)
print('\n'.join(out_lines[:60]))
