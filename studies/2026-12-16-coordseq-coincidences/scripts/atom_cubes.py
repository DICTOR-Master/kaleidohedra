"""DICTO 16 Dec 2026: "keep going on locating cubes in atoms; certain types of diamond and rare ices have cubic crystals" (cubic diamond;
ice Ic, the cubic ice whose oxygens sit on the diamond network; ice Ih = 2H). For every atom kind of every stacking: the cubes whose 8
corners are all atoms, with the atom as a corner, for edge a = sqrt2 x layer spacing (the cube of cubic diamond, a = 4/sqrt3 bonds) and
also every other edge up to EMAX found among the atoms. Reports, per atom kind, the number of cubes by edge and whether a cube body
diagonal lies along the stacking axis, with the h/c word around the atom. Atoms from the bond graph (coinc.py convention) out to bond
distance NB. Float geometry with tolerance 1e-6 (coordinates in Z[sqrt2]/3 exactly; survey). With Claude (Anthropic)."""
import os, itertools, numpy as np
from collections import Counter
exec(open('shell_solids.py').read().split('WORDS = os.environ')[0])
NB = int(os.environ.get('NB', '9')); EMAX = float(os.environ.get('EMAX', '2.4'))
WORDS = os.environ.get('WORDS', 'ABC,AB,ABAC,ABCACB,ABACBABC').split(',')
A = 4 / 3 ** .5
for st in WORDS:
    lab = hc(st)
    for k in range(len(st)):
        for u in (0, 1):
            S = shells(st, k, u, NB); P = np.array([pos(v) for sh in S for v in sh]); O = P[0]
            key = {tuple(np.round(q, 5)) for q in P}
            isat = lambda q: tuple(np.round(q, 5)) in key
            V = P[1:] - O; L = np.linalg.norm(V, axis=1)
            cubes = Counter(); axial = Counter()
            for e in sorted({round(float(x), 5) for x in L if x <= EMAX + 1e-9}):
                W = V[abs(L - e) < 1e-5]
                for x, y, z in itertools.combinations(W, 3):
                    if abs(x @ y) > 1e-6 or abs(x @ z) > 1e-6 or abs(y @ z) > 1e-6: continue
                    if all(isat(O + c) for c in (x + y, x + z, y + z, x + y + z)):
                        cubes[e] += 1
                        d = (x + y + z) / np.linalg.norm(x + y + z)
                        if abs(abs(d[2]) - 1) < 1e-6: axial[e] += 1
            word = ''.join(lab[(k + j) % len(st)] for j in range(-2, 3))
            print(f'{st} ({lab}) bilayer {k} [{lab[k]}] {"upper" if u else "lower"}  word around (k-2..k+2) {word}: cubes at this corner '
                  + (', '.join(f'edge {e:.4f}{" = a" if abs(e - A) < 1e-4 else ""}: {n} (body diagonal on the stacking axis: {axial[e]})' for e, n in sorted(cubes.items())) or 'none'), flush=True)
print('survey report (no claim)')
