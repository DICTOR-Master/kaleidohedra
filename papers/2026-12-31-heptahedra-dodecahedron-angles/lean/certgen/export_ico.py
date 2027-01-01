# Export Proposition 5(b) (icosahedron) data and module DodAngles/PropSIco.lean.
import json, sys
D = json.load(open('ico.json')); OUT = sys.argv[1]
def zz(v): return 2*v if v >= 0 else -2*v - 1
K = {'a': 0, 'b': 1, 'g': 2}
def termsP(L): return [[K[k]] + list(mu) + [zz(v[0]), zz(v[1])] for k, mu, v in L]
def lst(x): return '[' + ', '.join(str(v) for v in x) + ']'
def zi(v): return f'({v})' if v < 0 else str(v)
S = [(j, i, s) for j, i, lin, s, c in D['res'] if not lin]
L = [(j, i, termsP(D['linc'][f'{j},{i}'])) for j, i, lin, s, c in D['res'] if lin]
mid = D['mid']
tmpl = open('PropSIco.tmpl').read()
tmpl = tmpl.replace('@MID@', lst(mid))
tmpl = tmpl.replace('@S@', ',\n'.join(f'  ({j}, {i}, {zi(s[0])}, {zi(s[1])})' for j, i, s in S))
tmpl = tmpl.replace('@L@', ',\n'.join(f'  ({j}, {i}, [{", ".join(lst(t) for t in T)}])' for j, i, T in L))
open(f'{OUT}/PropSIco.lean', 'w').write(tmpl)
print(len(S), len(L))
