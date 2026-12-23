"""Part VI (23 Dec 2026): halves of the trapezo-rhombic dodecahedron 12-VI = (12)0-68 in the rational corners of Part IV's
P4Bee (the double bee-cell), for 10-XV, 10-XVI, 10-XVII; the members and planes used in the Lean entry. With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_halves import scan, I3, symmetries
from exact_cuts import volume
B = [(-1,0,0),(R(-1,2),R(-1,2),R(-1,2)),(R(-1,2),R(-1,2),R(1,2)),(R(-1,2),R(1,2),R(-1,2)),(R(-1,3),R(2,3),R(2,3)),(R(-1,6),R(-1,6),R(5,6)),
     (R(-1,6),R(5,6),R(-1,6)),(0,-1,0),(0,0,-1),(R(1,2),R(-1,2),R(-1,2)),(R(1,2),R(1,2),R(1,2)),(R(2,3),R(-1,3),R(2,3)),(R(2,3),R(2,3),R(-1,3)),(R(5,6),R(-1,6),R(-1,6))]
B = [tuple(R(x) for x in p) for p in B]
if __name__ == '__main__':
    allh = []
    for gold, nm in (('20 1072-48', '10-XV'), ('21 1090-3(10)', '10-XVI'), ('20 1153-48', '10-XVII')):
        h, V0 = scan(f'P4Bee TRD halves for {nm}', B, I3, gold, ts=[R(p, q) for q in (1, 2, 3, 4, 5, 6, 8) for p in range(-24, 25)])
        allh.append(h)
        for n, kind, V, F in h[:4]: print(f'      {nm} normal', tuple(str(x) for x in n), kind, 'volume', volume(V, F))
    for g in symmetries(B, I3):
        A, t = g
        print('   symmetry A =', [[str(x) for x in r] for r in A], 't =', [str(x) for x in t])
    print('FINAL ok' if all(allh) else 'FINAL FAIL (a decahedron not found among the halves)')
