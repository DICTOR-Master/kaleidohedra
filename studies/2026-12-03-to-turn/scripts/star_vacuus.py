# Is each star's surface made of one-third copies of Vacuus fins? (DICTO 3 Dec: "are they like vacuus in any way"; #87: the Vacuus
# of a solid = one fin (triangle centre-edge) per edge + one strut per corner.) With Claude (Anthropic). Exact (Fractions).
# For the star at atom X (c and h): each corner = (X, X+(Z-X)/3, X+(a-X)/3, X+(b-X)/3) for a cell with centre Z and a face (X, a, b).
# Claim: (i) the faces through X are each shared by exactly two corners (inner walls); (ii) the 48 faces not through X are each in
# exactly one corner (the surface), and each is the image under the homothety (centre X, ratio 1/3) of the Vacuus fin (Z, a, b) of
# its cell on the edge ab opposite X; (iii) these are all the fins on edges of the cells round X that do not pass through X.
# Controls: POSITIVE the same count from the cells directly; NEGATIVE ratio 1/2 does not give the 1/3 fins.
src = open('to_turn.py').read(); exec(src[:src.index('WORDS = ')])
from collections import Counter
from itertools import combinations
OK = True
def hom(X, p, r): return tuple(X[i] + r * (p[i] - X[i]) for i in range(3))
for name, w in (('c', 'ccccc'), ('h', 'hhhhh')):
    P = positions(w); S = atoms_of(P); C = cells(S); k = len(P) // 2
    ou, ov = OFF[P[k]]; X = (ou, ov, k)
    corners = []; fins = set()
    for kind, V in C:
        if X not in V: continue
        Z = centre(V)
        for f in faces(kind, V):
            if X not in f: continue
            a, b = [q for q in f if q != X]
            corners.append((kind, Z, a, b, (X, hom(X, Z, Fr(1, 3)), hom(X, a, Fr(1, 3)), hom(X, b, Fr(1, 3)))))
        for e in combinations(sorted(V), 2):
            if X not in e and d2(*e) == 1 and any(set(e) <= set(f) and X in f for f in faces(kind, V)): fins.add((frozenset(e), Z))
    fc = Counter(); outer = []
    for kind, Z, a, b, T in corners:
        for tri in combinations(T, 3):
            fc[frozenset(tri)] += 1
    for kind, Z, a, b, T in corners:
        for tri in combinations(T, 3):
            t = frozenset(tri)
            if X in t: OK &= fc[t] == 2
            else:
                OK &= fc[t] == 1
                OK &= t == frozenset(hom(X, p, Fr(1, 3)) for p in (Z, a, b)); outer.append((frozenset((a, b)), Z))
    inner_ok = all(fc[t] == 2 for t in fc if X in t)
    third = set(outer) == fins and len(outer) == 48
    neg = any(frozenset(hom(X, p, Fr(1, 2)) for p in (Z, a, b)) in fc for kind, Z, a, b, T in corners)
    kinds = Counter(kind for kind, *_ in corners)
    print(f"{name} star: {len(corners)} corners {dict(kinds)}; inner walls through the atom, each in 2 corners: {inner_ok}; "
          f"surface faces {len(outer)}, each in 1 corner and = 1/3 copy of the Vacuus fin (cell centre, edge opposite the atom): {third}; "
          f"fins on edges opposite the atom in the cells round it: {len(fins)}; NEGATIVE ratio 1/2 fins found: {neg}")
    OK &= inner_ok and third and not neg
print('FINAL ok' if OK else 'FINAL FAIL')
