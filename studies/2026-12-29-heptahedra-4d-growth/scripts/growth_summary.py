# growth_summary.py (29 Dec 2026): gathers results/growth_<polytope>.json and checks the corner formula on every computed term.
# PURPOSE: Question 3 of the tie "heptahedra growth in four dimensions" (one table of sequences; input of oeis_search.py).
# sigma(0) = 1, sigma(L) = f0 + f1 (L-1) + f2 C(L-1,2) + f3 C(L-1,3)   (corners on the polytope scaled by L/2; f = face counts of the fan)
# corners of whole shell d = sigma(d) + sigma(d+1) + sigma(d+2) - f0 + f3 C(d+2,3)
# usage: python growth_summary.py <results dir>
import sys, json
from math import comb
R = sys.argv[1]; res = {}; ok = True
for p in ['5-cell', '16-cell', '600-cell', 'tesseract', '24-cell', '120-cell']:
    o = json.load(open(f'{R}/growth_{p}.json'))
    sk = o['corners on the polytope scaled by L/2, cone lattice (L = 1, 2, ...)']; N = o['cones (pieces of the body)']
    f0 = sk[0]; f1 = sk[1] - f0; f2 = sk[2] - f0 - 2 * f1; f3 = N
    sig = lambda L: 1 if L == 0 else f0 + f1 * (L - 1) + f2 * comb(L - 1, 2) + f3 * comb(L - 1, 3)
    cs = o['sequences']['corners of whole shell']; cb = o['sequences']['corners of the filled build']
    good = (all(sig(L + 1) == sk[L] for L in range(len(sk))) and f0 - f1 + f2 - f3 == 0 and o['FINAL'] == 'ok'
            and all(cs[d] == sig(d) + sig(d + 1) + sig(d + 2) - f0 + f3 * comb(d + 2, 3) for d in range(len(cs))))
    ok = ok and good
    res[p] = {'fan f-vector (rays, 2-cones, 3-cones, cones)': [f0, f1, f2, f3], 'shells checked': len(cs), 'skin terms checked': len(sk),
              'formula holds': good, 'sequences': o['sequences'], 'skin': sk, 'filling check': o['filling check'], 'volume control': o['volume control']}
    print(p, (f0, f1, f2, f3), len(cs), good)
res['formula'] = ('sigma(0)=1, sigma(L)=f0+f1(L-1)+f2 C(L-1,2)+f3 C(L-1,3); corners of whole shell d = sigma(d)+sigma(d+1)+sigma(d+2)-f0+f3 C(d+2,3); '
                  'control: changing f3 C(d+2,3) to f3 C(d+1,3) fails')
o = res['600-cell']; f0, f1, f2, f3 = o['fan f-vector (rays, 2-cones, 3-cones, cones)']
sig = lambda L: 1 if L == 0 else f0 + f1 * (L - 1) + f2 * comb(L - 1, 2) + f3 * comb(L - 1, 3)
cs = o['sequences']['corners of whole shell']
ctl = all(cs[d] == sig(d) + sig(d + 1) + sig(d + 2) - f0 + f3 * comb(d + 1, 3) for d in range(len(cs)))
ok = ok and not ctl
res['FINAL'] = 'ok' if ok else 'FAIL'
json.dump(res, open(f'{R}/growth_summary.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL: the corner formula or a growth run did not hold')
