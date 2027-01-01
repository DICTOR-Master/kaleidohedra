# Theorem 4(a), second program, step 1: export the data of every window W(j, i), as defined in the study record (round 15):
# Q_k(t) = t^T G_k t (k = 1, 2, 3; rational), M(t) = sum_a m_a t_a with m_a = (p, q) meaning p + q*phi (phi = (1 + sqrt 5)/2), side sign sj.
# W(j, i) = { t in the open triangle : Q_k(t) * sj * M(t) < 0 for k = 1, 2, 3 }.
# Run in the study's scratch folder (it reads the definitions of r15a.py, which reads r14a.py and the earlier rounds).
# Usage: t4a_export_forms.py forms OUT.json          -> the forms of all 2256 ordered pairs (no decision is made here)
#        t4a_export_forms.py bern FIRST LAST OUT.json -> the first program's own Bernstein certificate (r15a.decide, depth 4) per pair,
#                                                       only to name which empty windows were already checked twice
import sys, os, json, io, contextlib
sys.path.insert(0, os.getcwd())   # the study modules (r9lib, dgeo, ...) live in the working folder
from fractions import Fraction as Fr
mode = sys.argv[1]; args = sys.argv[2:]; sb = open('r15a.py').read(); sys.argv = [sys.argv[0], '1']
with contextlib.redirect_stdout(io.StringIO()): exec(sb[sb.index('import sys'):sb.index('# control: the window test')].replace('DEPTH = int(sys.argv[1]); ', ''))
PAIRS = [(j, i) for j in MID for i in MID if i != j]
if mode == 'forms':
    out = []
    for j, i in PAIRS:
        G, m = forms(j, i)
        out.append({'j': j, 'i': i, 'tj': TYPE[j], 'ti': TYPE[i], 'sj': SJ[j],
                    'G': [[[str(G[k][a][b]) for b in range(3)] for a in range(3)] for k in range(3)],
                    'm': [[str(m[a][0]), str(m[a][1])] for a in range(3)]})
    json.dump(out, open(args[0], 'w')); print('pairs exported:', len(out))
else:
    A, B = int(args[0]), int(args[1]); out = []
    for j, i in PAIRS[A:B]:
        G, m = forms(j, i); r, w = decide(G, m, SJ[j], 4); out.append([j, i, r.split(':')[0]])
    json.dump(out, open(args[2], 'w')); print('pairs', A, B, 'bernstein results:', dict(__import__('collections').Counter(x[2] for x in out)))
