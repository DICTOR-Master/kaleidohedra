# Export Theorem 4(a) and Proposition 5 data to Lean, in the order of midPairs (j ascending, i ascending), tagged:
# Run order (python3 -I, in this folder; DODBOUND = path of HeptaFormula/DodBound.lean): cert.py -> cert.json; cert3.py 1 cert.json c3_r1.json;
# cert3.py 2 c3_r1.json c3_r2.json; sub.py -> c3_final.json; prop5.py -> prop5.json; wall.py -> wall.json; ico.py (needs
# IcoPrint.out); export2.py OUT (WinD*, WinNE, PropSD*); export3.py OUT (WallD*, WallNE); controls.py OUT.
#   WinD<k>.lean : (j, i, tag, L1, L2): tag 0 witness [[t], [u]]; 1 certificate L1; 2 halves L1, L2.
#   WinNE.lean   : the literal list of the 156 non-empty pairs.
#   PropSD<k>.lean : (j, i, ptag, zx, zy, lam): ptag 0 linear; 1 (S) with x, y (zigzag codes); 2 Stiemke lam.
import sys, json
sys.path.insert(0, '.')
from common import midI
C = json.load(open('c3_final.json')); P = json.load(open('prop5.json')); OUT = sys.argv[1]
pairs = [(j, i) for j in midI for i in midI if i != j]
def zz(v): return 2*v if v >= 0 else -2*v - 1
K = {'a': 0, 'b': 1, 'g': 2}
def terms0(X, Y, Cc):
    z = [0]*6
    return [[0]+z+[zz(X), 0], [1]+z+[zz(Y), 0], [2]+z+[zz(Cc), 0]]
def termsP(L): return [[K[k]] + list(mu) + [zz(v[0]), zz(v[1])] for k, mu, v in L]
def lst(x): return '[' + ', '.join(str(v) for v in x) + ']'
def lterms(T): return '[' + ', '.join(lst(t) for t in T) + ']'
ents = []
for j, i in pairs:
    v = C[f'{j},{i}']
    if v[0] == 'wit': ents.append((j, i, 0, [v[1][0], v[1][1]], [], 0.2))
    elif v[0] == 'cert': ents.append((j, i, 1, terms0(*v[1]), [], 1))
    elif v[0] == 'phi1': ents.append((j, i, 1, termsP(v[1]), [], 4))
    elif v[0] == 'phi2': ents.append((j, i, 1, termsP(v[1]), [], 25))
    elif v[0] == 'halves': ents.append((j, i, 2, termsP(v[1][0][1]), termsP(v[1][1][1]), 25))
    else: raise SystemExit(v[0])
HEAD = 'module\n\npublic import DodAngles.WinCert\n\n@[expose] public section\n\n/-!\n# {doc}\n\nWith Claude (Anthropic).\n-/\n\nnamespace DodAngles\n\n'
def write(name, doc, body, imp='WinCert'):
    open(f'{OUT}/{name}.lean', 'w').write(HEAD.replace('{doc}', doc).replace('DodAngles.WinCert', 'DodAngles.' + imp) + body + '\nend DodAngles\n')
chunks, cur, w = [], [], 0
for e in ents:
    if cur and w + e[5] > 200: chunks.append(cur); cur, w = [], 0
    cur.append(e); w += e[5]
chunks.append(cur)
names = []
for q, ch in enumerate(chunks):
    nm = f'WinD{q}'; names.append(nm)
    body = f'set_option maxRecDepth 100000 in\nset_option maxHeartbeats 4000000 in\n/-- Ordered pairs {ch[0][:2]} to {ch[-1][:2]} of middle cones, in the order of `midPairs`, with a witness (tag 0), an\nemptiness certificate (tag 1) or certificates on the two halves of the first cone (tag 2). -/\n'
    body += f'def {nm}D : List (ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) := [\n'
    body += ',\n'.join(f'  ({j}, {i}, {t}, {lterms(A)}, {lterms(B)})' for j, i, t, A, B, _ in ch) + ']\n\n'
    body += f'lemma {nm}D_ok : {nm}D.all entOK = true := by\n  decide +kernel\n'
    write(nm, f'Theorem 4(a), data part {q}: {len(ch)} ordered pairs of middle cones', body)
ne = [(j, i) for j, i, t, *_ in ents if t == 0]
write('WinNE', 'Theorem 4(a): the 156 ordered pairs of middle cones with a non-empty window (literal list)',
      '/-- The 156 ordered pairs with a non-empty window. -/\ndef nonEmptyW : List (ℕ × ℕ) := [' + ', '.join(f'({j}, {i})' for j, i in ne) + ']\n')
lin = set(P['linear'])
pe = []
for j, i in pairs:
    k = f'{j},{i}'
    if k in lin: pe.append((j, i, 0, 0, 0, []))
    elif k in P['S']: x, y = P['S'][k]; pe.append((j, i, 1, zz(x), zz(y), []))
    else: pe.append((j, i, 2, 0, 0, P['fail'][k]))
NE = set(ne)
pe = [e + (1 if (e[0], e[1]) in NE else 0,) for e in pe]
pnames = []
for q in range(0, len(pe), 600):
    ch = pe[q:q+600]; nm = f'PropSD{q // 600}'; pnames.append(nm)
    body = 'set_option maxRecDepth 100000 in\nset_option maxHeartbeats 4000000 in\n/-- Ordered pairs of middle cones in the order of `midPairs`: tag 0 linear, 1 (S) with the zigzag codes of `(x, y)`,\n2 not (S) with a Stiemke vector; last entry 1 iff the window is non-empty (Theorem 4(a)). -/\n'
    body += f'def {nm}D : List (ℕ × ℕ × ℕ × ℕ × ℕ × List ℕ × ℕ) := [\n' + ',\n'.join(f'  ({j}, {i}, {t}, {x}, {y}, {lst(L)}, {wt})' for j, i, t, x, y, L, wt in pe[q:q+600]) + ']\n\n'
    body += f'lemma {nm}D_ok : {nm}D.all pOK = true := by\n  decide +kernel\n'
    write(nm, f'Proposition 5, data part {q // 600}', body.replace('', ''), 'PropSCert')
print(len(names), 'WinD modules;', len(pnames), 'PropSD modules;', len(ne), 'non-empty')
print(' '.join(names + pnames))
