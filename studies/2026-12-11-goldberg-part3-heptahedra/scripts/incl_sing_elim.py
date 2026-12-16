"""Write the elimination problem of one (family, type, labelling) for Singular and run it: eliminate s, q, r (and u for the own type)
from the conditions + s(r - q^2)(r + 1) = 1; prints the elimination ideal in (b1, b2) as sympy-readable text. With Claude (Anthropic).
Usage: incl_sing_elim.py FAM TYPE m,k [own]"""
import sys, os, subprocess, time, sympy as sp
FAM, T, lab = sys.argv[1], int(sys.argv[2]), tuple(map(int, sys.argv[3].split(',')))
own = len(sys.argv) > 4
sys.argv = [sys.argv[0], FAM]
import incl_exact as X, incl_cad2 as C, incl_cad2_types as CT
q, r, s, b1, b2 = X.q, X.r, X.s, C.b1, C.b2; u = sp.Symbol('u')
Q = dict(C.labs)[lab]
F = [C.strip(f) for f in CT.conds(T, Q) if sp.expand(f) != 0]
F = [sp.numer(sp.together(f)) for f in F]
G = F + [s*(r - q**2)*(r + 1) - 1] + ([u*(q**2 + (r - 1)**2) - 1] if own and C.RID == 1 else [u*(q**2 + (r**2 - 3)**2) - 1] if own else [])
def sg(e): return str(sp.expand(e)).replace('**', '^')
vars_ = ('u,' if own else '') + 's,q,r,b1,b2'
prod = ('u*' if own else '') + 's*q*r'
nel = 4 if own else 3
METHOD = os.environ.get('METHOD', 'modstd')
ideal_I = 'ideal I = ' + ', '.join(sg(g) for g in G) + ';\n'
if METHOD == 'modstd':      # block order (eliminated variables first); exact Groebner basis by modular methods (modStd verifies)
    script = ('LIB "modstd.lib"; option(redSB); ring R = 0, (' + vars_ + '), (dp(' + str(nel) + '), dp(2));\n' + ideal_I +
              'ideal GB = modStd(I); ideal E; int k; int n = 0;\n'
              'for (k = 1; k <= ncols(GB); k++) { if (GB[k] != 0) { if (deg(GB[k], intvec(' + ','.join(['1'] * nel) + ',0,0)) == 0) { n++; E[n] = GB[k]; } } }\n'
              'print("BEGIN"); E; print("END"); quit;\n')
elif METHOD == 'slim':      # 16 Dec: slimgb in the block order (lighter memory, different reduction strategy); exact over Q
    script = ('option(redSB); ring R = 0, (' + vars_ + '), (dp(' + str(nel) + '), dp(2));\n' + ideal_I +
              'ideal GB = slimgb(I); ideal E; int k; int n = 0;\n'
              'for (k = 1; k <= ncols(GB); k++) { if (GB[k] != 0) { if (deg(GB[k], intvec(' + ','.join(['1'] * nel) + ',0,0)) == 0) { n++; E[n] = GB[k]; } } }\n'
              'print("BEGIN"); E; print("END"); quit;\n')
else:
    script = ('option(redSB); ring R = 0, (' + vars_ + '), dp;\n' + ideal_I + 'ideal E = eliminate(I, ' + prod + ');\n'
              'print("BEGIN"); E; print("END"); quit;\n')
SING = [p for p in __import__('glob').glob(os.path.join(sys.prefix, 'lib/python3*/site-packages/sage_wheels/bin/Singular'))][0]
t0 = time.time()
out = subprocess.run([SING, '-q', '--no-tty'], input=script, capture_output=True, text=True).stdout
body = out.split('BEGIN', 1)[1].split('END', 1)[0]
gens = [line.split('=', 1)[1].strip() for line in body.splitlines() if line.strip().startswith('E[')]
print(f'FAM {FAM} type {T} {lab}{" own" if own else ""}: {len(gens)} generators ({time.time()-t0:.1f} s)')
for g in gens: print('GEN', g.replace('^', '**'))
