# The swap key on slanted hexagons, checked over EVERY contact (DICTO 7 Dec 2026). With Claude (Anthropic). Exact combinatorics.
# A cell of type (x, y) carries on each slanted hexagon: bumps of shape x on the three corners of the FAR half (0, 1, 2) and sockets of
# shape y on the NEAR half (3, 4, 5). Two faces meet with corners paired by a reversal and any of 6 turns, and also without reversal
# (12 matchings: the cells have mirror planes, so mirrored placements are real placements). A matching FITS iff every bump meets a socket
# of the same shape. Legal (from the keep/swap rule): sideways contacts (x, y) | (y, x).
import itertools
types = ['cc', 'ch', 'hc', 'hh']
def face(t): return [('bump', t[0])] * 3 + [('sock', t[1])] * 3
def fits(A, B):
    fa, fb = face(A), face(B)
    for rev in (True, False):
        for r in range(6):
            pair = [((-i) % 6 if rev else i) for i in range(6)]; pair = [(p + r) % 6 for p in pair]
            if all((a[0] == 'bump' and fb[pair[i]] == ('sock', a[1])) or (a[0] == 'sock' and fb[pair[i]] == ('bump', a[1]))
                   for i, a in enumerate(fa)): return True
    return False
ok = True
for A, B in itertools.combinations_with_replacement(types, 2):
    legal = (A == B[::-1]); f = fits(A, B); ok &= (f == legal)
    print(f'{A}|{B}: legal {legal}, key fits {f}', '' if f == legal else '  <-- MISMATCH')
print('FINAL ok' if ok else 'FINAL FAIL')
