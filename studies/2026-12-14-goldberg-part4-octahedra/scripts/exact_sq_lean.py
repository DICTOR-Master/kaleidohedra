"""Part IV (18 Dec 2026). Purpose: check exactly that goldberg8XV, goldberg8XVI, goldberg8XVII as the Lean entry defines them
(P4SqHoneycomb.lean) are Goldberg's pieces: sqCell = cell12 1 1 1/2 1/2 1/2 cut by n2 . z <= 0 and n1 . z <= 0. Checks for each:
(1) the corners of the cell are the 18 points of the docstring; (2) the quarter has Goldberg's signature (8 faces, his edge count
and formula: 8-XV F8 E17 1232-1(10), 8-XVI F8 E16 1214-28, 8-XVII F8 E18 1412-(12)); (3) its volume is a quarter of the cell's;
(4) the two planes are perpendicular and the mirror of the proof keeps n2. Control: the plane pair of 8-XVI with n2 = (1, 1, 0)
gives a different solid. EXACT (Fractions). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature
from exact_ix_lean import H12, pts
h = R(1, 2); H = H12(R(1), R(1), h, h, h); V = polytope(H); F = faces(V, H); vol = volume(V, F)
ok1 = set(V) == {(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-h, h)} | {(x, 0, z) for x in (-1, 1) for z in (-1, 1)} | \
      {(0, y, z) for y in (-1, 1) for z in (-1, 1)} | {(0, 0, R(3, 2)), (0, 0, -R(3, 2))}
print(f'(1) cell corners = the 18 points: {ok1} ({len(V)} corners)')
def quarter(n2, n1):
    Hq = H + [(tuple(R(x) for x in n2), R(0)), (tuple(R(x) for x in n1), R(0))]; Vq = polytope(Hq); Fq = faces(Vq, Hq)
    return signature(Vq, Fq), volume(Vq, Fq)
GOLD = {'8-XV': ((-1, -1, 2), (1, -1, 0), 'F8 E17 1232-1(10)', lambda z: (z[1], z[0], z[2])),
        '8-XVI': ((1, 1, 1), (1, -1, 0), 'F8 E16 1214-28', lambda z: (z[1], z[0], z[2])),
        '8-XVII': ((3, 0, -4), (0, 1, 0), 'F8 E18 1412-(12)', lambda z: (z[0], -z[1], z[2]))}
ok = ok1
for name, (n2, n1, want, mir) in GOLD.items():
    s, vq = quarter(n2, n1)
    perp = sum(a * b for a, b in zip(n2, n1)) == 0 and mir(n2) == n2 and tuple(-c for c in n1) == mir(n1)
    good = s == want and vq == vol / 4 and perp
    print(f'{name}: Lean quarter {s} (Goldberg {want}); volume a quarter: {vq == vol / 4}; planes perpendicular, mirror keeps n2: {perp}')
    ok = ok and good
sc, _ = quarter((1, 1, 0), (1, -1, 0)); okc = sc not in [g[2] for g in GOLD.values()]
print(f'control n2 = (1, 1, 0): {sc} (none of the three: {okc})')
print('FINAL ok' if ok and okc else 'FINAL FAIL')
