# Write controls/RejectWin.lean (each example must be rejected) and controls/AcceptWin.lean (their positive twins).
import json, sys
C = json.load(open('c3_final.json')); P = json.load(open('prop5.json')); OUT = sys.argv[1]
def zz(v): return 2*v if v >= 0 else -2*v - 1
def lst(x): return '[' + ', '.join(str(v) for v in x) + ']'
def terms0(X, Y, Cc):
    z = [0]*6
    return [[0]+z+[zz(X), 0], [1]+z+[zz(Y), 0], [2]+z+[zz(Cc), 0]]
K = {'a': 0, 'b': 1, 'g': 2}
def termsP(L): return [[K[k]] + list(mu) + [zz(v[0]), zz(v[1])] for k, mu, v in L]
def lt(T): return '[' + ', '.join(lst(t) for t in T) + ']'
k0 = next(k for k in sorted(C, key=lambda k: tuple(map(int, k.split(',')))) if C[k][0] == 'cert' and k in P['S'] and k.startswith('0,'))
j0, i0 = k0.split(',')
cert03 = lt(terms0(*C[k0][1]))
t, u = C['0,12'][1]
hv = C['4,34'][1]
hA, hB = lt(termsP(hv[0][1])), lt(termsP(hv[1][1]))
sx, sy = ['(%d)' % v if v < 0 else str(v) for v in P['S'][k0]]
lam = P['fail']['0,12']
H = 'import DodAngles.PropS\nimport DodAngles.WallMain\n'
rej = H + '/-! Negative controls for Theorems 4(a), 4(b) and Proposition 5: every `example` below must be REJECTED. -/\nopen HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles\n\n'
acc = H + '/-! The positive twins of `RejectWin.lean`: every `example` below must be ACCEPTED. -/\nopen HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles\n\n'
def pr(n, doc, stmt, tac, doc2, stmt2, tac2):
    global rej, acc
    doc, doc2 = [d.replace('{j0}', j0).replace('{i0}', i0) for d in (doc, doc2)]
    rej += f'-- W{n}. {doc}\nexample : {stmt} := by {tac}\n'
    acc += f'-- W{n}. {doc2}\nexample : {stmt2} := by {tac2}\n'
pr(1, 'The emptiness certificate of the pair ({j0}, {i0}) used for the non-empty pair (0, 12).',
   f'certOK (cone 0) (cone 12) (decC {cert03}) = true', 'decide +kernel',
   'The same certificate for its own pair ({j0}, {i0}).', f'certOK (cone {j0}) (cone {i0}) (decC {cert03}) = true', 'decide +kernel')
pr(2, 'The witness of the pair (0, 12) used for the empty pair ({j0}, {i0}).',
   f'witOK (cone {j0}) (cone {i0}) ({t[0]}, {t[1]}, {t[2]}) ({u[0]}, {u[1]}, {u[2]}) = true', 'decide +kernel',
   'The same witness for (0, 12).', f'witOK (cone 0) (cone 12) ({t[0]}, {t[1]}, {t[2]}) ({u[0]}, {u[1]}, {u[2]}) = true', 'decide +kernel')
pr(3, 'The mirror segment left out: the certificate of one half of cone 4 used for the whole cone against cone 34.',
   f'certOK (cone 4) (cone 34) (decC {hA}) = true', 'decide +kernel',
   'The two halves, with the mirror segment.', f'halvesOK (cone 4) (cone 34) (decC {hA}) (decC {hB}) = true', 'decide +kernel')
pr(4, 'An (S) combination of the pair ({j0}, {i0}) used for (0, 12), where (S) fails.',
   f'sOK (cone 0) (cone 12) {sx} {sy} = true', 'decide +kernel',
   'The same combination for ({j0}, {i0}).', f'sOK (cone {j0}) (cone {i0}) {sx} {sy} = true', 'decide +kernel')
pr(5, 'A Stiemke vector of the pair (0, 12) used for ({j0}, {i0}), where (S) holds.',
   f'stOK (cone {j0}) (cone {i0}) {lst(lam)} = true', 'decide +kernel',
   'The same vector for (0, 12).', f'stOK (cone 0) (cone 12) {lst(lam)} = true', 'decide +kernel')
pr(6, 'One window too many.', 'nonEmptyW.length = 157', 'decide +kernel', 'The count.', 'nonEmptyW.length = 156', 'decide +kernel')
pr(7, 'One wall position too few.', 'nonEmptyWall.length = 215', 'decide +kernel', 'The count.', 'nonEmptyWall.length = 216', 'decide +kernel')
pr(8, 'The pair (0, 12) claimed linear.', 'isLin (cone 0) (cone 12) = true', 'decide +kernel',
   'A linear pair.', 'isLin (cone 0) (cone 47) = true', 'decide +kernel')
open(f'{OUT}/RejectWin.lean', 'w').write(rej); open(f'{OUT}/AcceptWin.lean', 'w').write(acc)
ax = H + 'import DodAngles.WinMain\n' + ''.join(f'#print axioms DodAngles.{n}\n' for n in
  ['cert_sound', 'halves_sound', 'windows', 'windows_disjoint', 'walls', 'propS_sound', 'isLin_iff', 'propS_of_sOK',
   'not_propS_of_stOK', 'lin_iff', 'propS_iff', 'counts', 'window_split', 'linear_partners_disjoint'])
open(f'{OUT}/AxiomsWin.lean', 'w').write(ax)
