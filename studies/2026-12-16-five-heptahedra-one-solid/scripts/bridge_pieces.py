"""DICTO 16 Dec 2026: "which Catalan and Archimedean bodies go part way towards this goal; maybe the irregular faces are closer
than we imagine". For every distinct DICTO-type piece of the piece table (Platonic, Catalan, Archimedean incl. snubs, Penrose,
regular): (1) which angle classes its dihedral angles use (r pi/120 plus halves of a = arctan(1/sqrt2), b = arctan 2,
c = arcsin(2/3); 'other' = outside that span); a piece using BOTH the cubic class a and a golden class b or c goes part way to a
common piece; (2) which of its faces are similar (any scale) to faces of the five DICTO Heptahedra (a face bridge). With Claude."""
import sys, os, itertools, numpy as np
os.chdir('/tmp/hnet/hepta')
src = open('piece_table.py').read(); exec(src[:src.index("add('Regular tetrahedron'")] + src[src.index("add('Regular tetrahedron'"):].split('\n')[0])
import common_search as CS
import faces_similar as FS   # runs its own report once (cheap); gives faces(), sig(), canon(), and the five pieces
five = {}
for nm, H in FS.pieces.items():
    for n, idx in FS.faces(H): five.setdefault(FS.canon(FS.sig(H, idx)), set()).add(nm[0].upper())
print('\n================ BRIDGE TABLE ================')
mix = []
for k, (group, solid, lab, T) in REP.items():
    T = np.array(T); dh = CS.dihedrals(T); co = [CS.classify(b) for _, b in dh]
    cls = set()
    for c in co:
        if c is None: cls.add('other'); continue
        for t, nmk in ((1, 'a'), (2, 'b'), (3, 'c')):
            if c[t]: cls.add(nmk)
    H = np.array(cut(list(T)), float); fb = set()
    for n, idx in FS.faces(H):
        c = FS.canon(FS.sig(H, idx))
        if c in five: fb |= five[c]
    tag = ''.join(sorted(cls)) or 'rational only'
    if 'a' in cls and ({'b', 'c'} & cls): mix.append((group, solid, lab))
    print(f'{group:20s} {solid:32s} {lab:28s} classes {tag:12s} faces similar to DICTO pieces: {"".join(x for x in "DICTO" if x in fb) or "-"}', flush=True)
print(f'\npieces using the cubic class AND a golden class (part way to a common piece): {len(mix)}')
for m in mix: print('   ', m)
print('FINAL ok' if len(REP) >= 38 else 'FINAL FAIL (piece table too short)')
