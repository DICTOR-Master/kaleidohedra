# Heptahedra in real SiC polytypes (DICTO 7 Dec 2026: heptahedra mimicking packings; overnight start). With Claude (Anthropic). Float.
# Each polytype word -> its h/c letters -> which of the four oxygen-type cells occur (own letter, next letter on the bonded side) -> the
# DICTO heptahedron kinds needed (centroid split; unkeyed shapes and keyed kinds, as ice_kinds_keyed_centroid.py).
import itertools, numpy as np
src = open('ice_kinds_keyed_centroid.py').read(); exec(src.split('U0, U1 = set(), set()')[0])
POLY = {'2H': 'AB', '3C': 'ABC', '4H': 'ABAC', '6H': 'ABCACB', '8H': 'ABACBABC', '15R': 'ABCBACABACBCACB', '21R': 'ABCACBCABACABCBABCBCA'}
def letters(w): return ['h' if w[i - 1] == w[(i + 1) % len(w)] else 'c' for i in range(len(w))]
KP = {name: keyed_pieces(F, name) for name, F in cellsF.items()}
ok = True
for p, w in POLY.items():
    L = letters(w); used = set()
    for i in range(len(w)):
        used.add(L[i] + L[(i - 1) % len(w)]); used.add(L[i] + L[(i + 1) % len(w)])
    U0 = set(); U1 = set()
    for c in used: U0 |= {s for s, _ in KP[c]}; U1 |= set(KP[c])
    print(f'{p:4s} {w:22s} letters {"".join(L):22s} cells {sorted(used)}: {len(U0)} heptahedron shapes, {len(U1)} keyed kinds')
    if p == '3C': ok &= used == {'cc'}
    if p == '2H': ok &= used == {'hh'}
print('FINAL ok' if ok else 'FINAL FAIL (pure controls)')
