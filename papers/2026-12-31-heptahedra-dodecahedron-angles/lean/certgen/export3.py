# Export Theorem 4(b) data: positions (j, w, i) in the order of wallPos, tagged:
# 0 witness [[1, p, q], u]; 1 certificate; 2 halves (wall split at its mirror ray); 3 the whole wall in a mirror plane.
import sys, json
sys.path.insert(0, '.')
from common import midI
W = json.load(open('wall.json')); OUT = sys.argv[1]
def zz(v): return 2*v if v >= 0 else -2*v - 1
K = {'a': 0, 'b': 1, 'g': 2}
def termsP(L): return [[K[k]] + list(mu) + [zz(v[0]), zz(v[1])] for k, mu, v in L]
def lst(x): return '[' + ', '.join(str(v) for v in x) + ']'
def lterms(T): return '[' + ', '.join(lst(t) for t in T) + ']'
WT = {'phi0': 1, 'phi1': 4, 'phi2': 25}
ents = []
for j in midI:
    for w in range(3):
        for i in midI:
            if i == j: continue
            v = W[f'{j},{w},{i}']
            if v[0] == 'wit': ents.append((j, w, i, 0, [v[1][0], v[1][1]], [], 0.2))
            elif v[0] in WT: ents.append((j, w, i, 1, termsP(v[1]), [], WT[v[0]]))
            elif v[0] == 'halves': ents.append((j, w, i, 2, termsP(v[1][0][1]), termsP(v[1][1][1]), 25))
            elif v[0] == 'mirwall': ents.append((j, w, i, 3, [], [], 0.2))
            else: raise SystemExit(v)
HEAD = 'module\n\npublic import DodAngles.WallCert\n\n@[expose] public section\n\n/-!\n# {doc}\n\nWith Claude (Anthropic).\n-/\n\nnamespace DodAngles\n\n'
def write(name, doc, body):
    open(f'{OUT}/{name}.lean', 'w').write(HEAD.replace('{doc}', doc) + body + '\nend DodAngles\n')
chunks, cur, wsum = [], [], 0
for e in ents:
    if cur and wsum + e[6] > 300: chunks.append(cur); cur, wsum = [], 0
    cur.append(e); wsum += e[6]
chunks.append(cur)
names = []
for q, ch in enumerate(chunks):
    nm = f'WallD{q}'; names.append(nm)
    body = f'set_option maxRecDepth 100000 in\nset_option maxHeartbeats 4000000 in\n/-- Positions {ch[0][:3]} to {ch[-1][:3]} (middle cone, wall, middle cone), in the order of `wallPos`. -/\n'
    body += f'def {nm}D : List (ℕ × ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) := [\n'
    body += ',\n'.join(f'  ({j}, {w}, {i}, {t}, {lterms(A)}, {lterms(B)})' for j, w, i, t, A, B, _ in ch) + ']\n\n'
    body += f'lemma {nm}D_ok : {nm}D.all wentOK = true := by\n  decide +kernel\n'
    write(nm, f'Theorem 4(b), data part {q}: {len(ch)} positions', body)
ne = [(j, w, i) for j, w, i, t, *_ in ents if t == 0]
write('WallNE', 'Theorem 4(b): the 216 positions with a coincidence (literal list)',
      '/-- The 216 positions (middle cone, wall, middle cone) where a ray of the open wall, in no mirror plane, shares its\nclass with a ray strictly inside the second cone. -/\ndef nonEmptyWall : List (ℕ × ℕ × ℕ) := [' + ', '.join(f'({j}, {w}, {i})' for j, w, i in ne) + ']\n')
print(len(names), len(ne)); print(' '.join(names))
