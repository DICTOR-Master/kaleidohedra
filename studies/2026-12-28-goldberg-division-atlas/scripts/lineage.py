"""Roots of The Goldberg Concordance (DICTO 28 Dec 2026: "Goldberg space-fillers can only have all the perfect space-fillers as
parents"; perfect = "any and all": Fedorov's five parallelohedra first, also regular-faced fillers and Voronoi cells of regular point
sets). Each parent solid named in the concordance gets ONE step towards a root, with the operation and its source (Goldberg's text or
our build); the chain of every symbol is then followed to its root. 'to check' marks a step not yet established. With Claude (Anthropic)."""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
ROOTS = {'Fedorov: truncated octahedron', 'Fedorov: rhombic dodecahedron', 'Fedorov: hexagonal prism', 'Fedorov: parallelepiped',
         'Fedorov: elongated dodecahedron', 'Voronoi: diamond (16-I)', 'Voronoi: orbits of cubic space groups (Koch)'}
STEP = {  # parent (as the concordance names it, lower case) -> (next, operation, source)
 'truncated octahedron': ('Fedorov: truncated octahedron', 'is', 'Fedorov'),
 'rhombic dodecahedron': ('Fedorov: rhombic dodecahedron', 'is', 'Fedorov'),
 'hexagonal prism': ('Fedorov: hexagonal prism', 'is (centrally symmetric base)', 'Fedorov'),
 'symmetric hexagonal prism': ('Fedorov: hexagonal prism', 'is', 'Fedorov'),
 'hexagonal prism (column)': ('Fedorov: hexagonal prism', 'is', 'Part IV 8-XXX'),
 'hexagonal prism (sliced 7-xxviii)': ('Fedorov: hexagonal prism', 'is', 'Goldberg 1981 s.7'),
 'square prism (sliced 7-xxvii)': ('Fedorov: parallelepiped', 'is', 'Goldberg 1981 s.7'),
 'triangular prism (sliced 7-xxix)': ('triangular prism', 'is', 'Goldberg 1981 s.7'),
 'triangular prism': ('Fedorov: parallelepiped', 'half (diagonal plane of a rhombic prism)', 'elementary'),
 '16-i': ('Voronoi: diamond (16-I)', 'is (cap height 1/4)', 'Part II'),
 'pencil cube': ('Fedorov: parallelepiped', 'cube with the pyramids of alternate exploded cubes (regrouping of the cube tiling)', 'Goldberg 1981d p.79'),
 'square honeycomb cell': ('Fedorov: parallelepiped', 'two layers of square prisms, corrugated interface', 'Goldberg 1981d'),
 'rectangular cell 12-ii': ('Fedorov: parallelepiped', 'two layers of rectangular prisms, corrugated interface', 'Goldberg 1981d'),
 '12-ii-0': ('rectangular cell 12-ii', 'lateral edges reduced to zero', 'Goldberg 1981d'),
 'rhombic cell 12-iii': ('Fedorov: parallelepiped', 'two layers of rhombic prisms, corrugated', 'Goldberg 1981d'),
 '12-iii-0': ('rhombic cell 12-iii', 'lateral edges reduced to zero', 'Goldberg 1981d'),
 'trapezoidal cell 12-v': ('trapezoid prism', 'two layers of trapezoid prisms, corrugated', 'Goldberg 1981d'),
 '12-v-0': ('trapezoidal cell 12-v', 'lateral edges reduced to zero', 'Goldberg 1981d'),
 'trapezoid prism': ('Fedorov: parallelepiped', 'half (two trapezoids make a parallelogram)', 'elementary'),
 'double bee-cell': ('Fedorov: hexagonal prism', 'two layers of hexagonal prisms, interface shifted to a corner (twolayer.py control)', 'Goldberg 1981d; this study'),
 'double bee-cell (mirror)': ('double bee-cell', 'mirror', ''),
 '12-vi-0': ('double bee-cell', 'lateral edges reduced to zero', 'Goldberg 1981d'),
 '12-vi-0 (mirror)': ('12-vi-0', 'mirror', ''),
 'triangular-prism cell 13-iii': ('triangular prism', 'two layers of triangular prisms, corrugated', 'Goldberg 1979; Part IV'),
 '13-iii': ('triangular-prism cell 13-iii', 'is', ''), '13-iii-0': ('13-iii', 'prismatic edges reduced to zero', 'Goldberg 1979'),
 'sliced column': ('Fedorov: hexagonal prism', '60-degree screw of the regular hexagonal prism', 'Goldberg 1981o'),
 'four 7-xxvii': ('7-xxvii', 'union of four (two of each hand)', 'Part V'), 'four 7-xxvii-1': ('7-xxvii', 'union of four, prisms added', 'Part V'),
 '7-xxvii': ('Fedorov: parallelepiped', 'pinwheel eighth of the square prism', 'Goldberg 1978'),
 'four 7-xxix': ('7-xxix', 'union of four (two of each hand)', 'Part V; Part VII'),
 '7-xxix (reduced modified type 3 hexagonal prism)': ('7-xxix', 'union of four', 'Part VII step 8'),
 '7-xxix-1 (modified type 3 hexagonal prism)': ('7-xxix', 'union of four 7-XXIX-1 (prism added)', 'Part VII step 8'),
 '7-xxix': ('triangular prism', 'pinwheel sixth', 'Goldberg 1978'),
 'capped cube (7-cube star)': ('Fedorov: parallelepiped', "Stein's seven-cube cross of the cube tiling, capped", 'Goldberg 1978/1981o'),
 'capped cube (13-cube star)': ('Fedorov: parallelepiped', "Stein's thirteen-cube cross, capped", 'Goldberg 1981o'),
 'capped cube (half-cube star)': ('Fedorov: parallelepiped', 'half-cube cross, capped', 'Goldberg 1981o'),
 'seven-cube star': ('Fedorov: parallelepiped', "Stein's cross of the cube tiling", 'Goldberg'), 'thirteen-cube star': ('Fedorov: parallelepiped', "Stein's cross", 'Goldberg'),
 'four-cube star': ('Fedorov: parallelepiped', 'cross of the cube tiling', 'Goldberg'),
 'symmetric pentagonal prism': ('pentagon prism', 'is', ''), 'pentagon prism': ('Fedorov: hexagonal prism', 'to check: which pentagon pairs make a centrally symmetric hexagon', ''),
 'ten-of-diamonds': ('to check', 'to check (source of the ten-of-diamonds in Goldberg 1976?)', ''),
 '8-v': ('to check', 'stretched square bipyramid: to check', ''),
 'symmetric 8-ii': ('hexagon prism type 2', 'is', ''), 'symmetric 8-iii': ('hexagon prism type 3', 'is', ''),
 'hexagon prism type 2': ('to check', 'to check: type-2 hexagons pair into a centrally symmetric hexagon?', ''),
 'hexagon prism type 3': ('triangular prism', 'type-3 hexagon = equilateral triangle + three reflected triangles (Part VII step 6): 7-XXIX unions', 'Part VII'),
 'square prism': ('Fedorov: parallelepiped', 'is', ''), 'prism of square section': ('Fedorov: parallelepiped', 'is', ''), 'cube': ('Fedorov: parallelepiped', 'is', ''),
 'rhombohedron': ('Fedorov: parallelepiped', 'is', ''), 'rhombic prism': ('Fedorov: parallelepiped', 'is', ''),
 'isosceles trapezoidal prism': ('trapezoid prism', 'is', ''), 'symmetric quadrilateral prism': ('quadrilateral prism', 'is', ''),
 'quadrilateral prism': ('Fedorov: hexagonal prism', 'two copies (one turned a half-turn) make a centrally symmetric hexagon prism', 'elementary'),
 '7-xxviii': ('Fedorov: hexagonal prism', 'pinwheel twelfth of the regular hexagonal prism', 'Goldberg 1978'), '7-xxvii-1': ('7-xxvii', 'prism added', 'Goldberg 1978'),
 '8-xxvii': ('truncated octahedron', '1/6', 'Goldberg 1981o'), '8-xxvii-0': ('8-xxvii', 'bottom prism removed', 'Goldberg 1981o'),
 '16-faced space-filler': ('16-i', 'is', ''), '14-faced truncated octahedron': ('truncated octahedron', 'is', ''),
 'nine-faced quarter of the 16-faced filler': ('16-i', '1/4', 'Goldberg 1981o'),
 'skewed double bee-cell': ('double bee-cell', 'skew (affine)', 'Goldberg 1978'), 'rhombic honeycomb': ('rhombic cell 12-iii', 'is', ''),
 'rectangular honeycomb': ('rectangular cell 12-ii', 'is', ''), 'double rhombic honeycomb': ('rhombic cell 12-iii', 'to check: doubled', ''),
 'skewed square honeycomb': ('square honeycomb cell', 'skew (affine)', ''),
 'regular hexagonal prism': ('Fedorov: hexagonal prism', 'is', ''), 'inclined prism of regular hexagonal section': ('Fedorov: hexagonal prism', 'is (affine)', ''),
 'equilateral triangular prism': ('triangular prism', 'is', ''), 'prism of isosceles triangular section': ('triangular prism', 'is', ''),
 'prism of rectangular isosceles pentagon section': ('pentagon prism', 'is', ''), 'pentagonal prism': ('pentagon prism', 'is', ''),
 '7-xxx': ('triangular prism', 'trimmed inclined equilateral triangular prism', 'Goldberg 1978'),
 'double rhombic dodecahedron': ('Fedorov: rhombic dodecahedron', 'two joined (to check: which join)', 'Goldberg 1976'),
 'diamond-seven': ('double rhombic dodecahedron', '1/2 (to check)', 'Goldberg 1976'), '7-xiv': ('double rhombic dodecahedron', '1/4', 'Goldberg 1978'),
 '7-xiv-0': ('7-xiv', 'edge reduced', ''),
 'capped quadrilateral prism': ('to check', 'to check', ''), 'space-filling octahedron': ('to check', 'to check (1977: which octahedron?)', ''),
 'five-faced space-filler 5-xii': ('to check', 'to check (Part I)', ''), 'double triangular pyramid': ('to check', 'to check (Sommerville tetrahedra)', ''),
}
def chain(p, seen=()):
    p = (p or '').lower().strip()
    if p in ROOTS or p.startswith('fedorov:') or p.startswith('voronoi:'): return [p]
    if p in seen or p not in STEP: return [p, 'NOT TRACED']
    nxt, op, src = STEP[p]
    if nxt == 'to check' or 'to check' in op: return [p, 'TO CHECK']
    return [p] + chain(nxt, seen + (p,))
SYM = {  # symbols whose construction is not 'a part of X': their own first step (Goldberg's captions / our builds)
 '6-I': 'quadrilateral prism', '7-I': 'pentagon prism type 1', '7-II': 'pentagon prism', '7-III': 'pentagon prism', '7-IV': 'pentagon prism',
 '7-V': 'pentagon prism', '7-VI': 'pentagon prism', '7-VII': 'pentagon prism', '7-VIII': 'pentagon prism', '7-IX': 'pentagon prism',
 '7-II-s': 'pentagon prism', '7-IX-s': 'pentagon prism', '7-II-s-0': 'pentagon prism', '7-III-s-0': 'pentagon prism', '7-IX-s-0': 'pentagon prism',
 '7-XXVII-1': '7-xxvii', '7-XXVIII-1': '7-xxviii', '7-XXIX-1': '7-xxix', '6-XVI': 'double triangular pyramid',
 '10-II': 'ten-of-diamonds', '10-XXV': 'ten-of-diamonds', '6-XXI': 'seven-cube star',
 '8-I': 'hexagon prism type 1', '8-II': 'hexagon prism type 2', '8-III': 'hexagon prism type 3', '8-I-s': 'hexagon prism type 1',
 '8-I-s-0': 'hexagon prism type 1', '8-II-s-0': 'hexagon prism type 2', '8-III-s-0': 'hexagon prism type 3', '8-I-1-0': 'sliced column',
 '8-V': '8-v', '8-VI': 'Fedorov: parallelepiped', '8-VI-0': 'triangular prism', '8-XXVII-0': '8-xxvii', '9-XVII': '8-xxvii', '9-XVIII': '8-xxvii-0',
 '12-II': 'rectangular cell 12-ii', '12-II-0': '12-ii-0', '12-III': 'rhombic cell 12-iii', '12-III-0': '12-iii-0', '12-V': 'trapezoidal cell 12-v',
 '12-V-0': '12-v-0', '12-VI': 'double bee-cell', '12-VI-0': '12-vi-0', '12-VII': 'parallelogram cell 12-vii', '12-VII-0': 'parallelogram cell 12-vii',
 '12-IV': 'rhombic dodecahedron', '12-I': 'pencil cube',   # Goldberg 1981d table: 12-I Pencil cube, 12-IV Rhombic dodecahedron
 '7-XVIII': 'unsymmetric dodecahedron', '7-XVIII-0': 'unsymmetric dodecahedron',
 '13-I': 'pentagon prism', '13-I-0': 'pentagon prism', '14-VIII': 'pentagon prism', '13-III': 'triangular-prism cell 13-iii', '13-III-0': '13-iii-0',
 '14-IV': 'Fedorov: hexagonal prism', '14-V': 'Fedorov: hexagonal prism', '13-II': 'double bee-cell', '13-IV': 'Fedorov: hexagonal prism',
 '13-V': '16-i', '14-VI': 'triangular prism', '14-VII': 'triangular prism', '14-II': 'truncated octahedron', '14-III': 'triangular prism', '16-I': '16-i', '14-I': 'truncated octahedron',
}
STEP['unsymmetric dodecahedron'] = ('rhombic cell 12-iii', 'Goldberg 1981d rhombic honeycomb cell with corrugated ends, no mirror (Part III 12 Dec reading, t18_pilot.py, Lean t18_isTiling); quartered by x = 0, y = 0', 'Part III; Goldberg 1978 p. 181, 1981d')
STEP['pentagon prism type 1'] = ('Fedorov: hexagonal prism', 'two copies (half-turn about the midpoint of DE) make a convex centrally symmetric hexagon, exact (pentaroot.py note)', 'this study')
STEP['pentagon prism'] = ('to check', 'types 2-5: no convex centrally symmetric union of one or two translation cells (pentaroot.py, float); parent = prism over a plane tiling', '')
STEP['hexagon prism type 1'] = ('to check', 'to check: type-1 hexagons (opposite sides parallel and equal when centrally symmetric) pair into a parallelogon?', '')
STEP['parallelogram cell 12-vii'] = ('Fedorov: parallelepiped', 'two layers of parallelogram prisms, corrugated', 'Goldberg 1981d')
for k in ('9-XXIII', '9-XXIV', '9-XXV', '9-XXVI', '9-XXVII', '9-XXVIII', '9-XXIX'): SYM[k] = 'Voronoi: orbits of cubic space groups (Koch)'
# ---- Fable areas 2, 5, 7, 7a (29 Dec 2026): steps settled by exact checks (fa7a_pentagons.py, fa7_hexagons.py, fa7_roots.py) ----
ROOTS |= {'plane tiling: type 2 pentagon', 'plane tiling: type 5 pentagon', 'plane tiling: type 1 hexagon', 'plane tiling: type 2 hexagon'}
STEP['pentagon prism type 2'] = ('plane tiling: type 2 pentagon', 'generic member (c not e), standard tiling: the only convex union of up to 60 tiles is the single tile; members with c = e group by fours into a centrally symmetric hexagon (Fedorov: hexagonal prism)', 'this study, area 7a')
STEP['pentagon prism type 3'] = ('Fedorov: hexagonal prism', 'three copies about the 120 degree corner make a regular hexagon, every member', 'this study, area 7a')
STEP['pentagon prism type 4'] = ('Fedorov: hexagonal prism', 'four copies (quarter turns about the two right-angle corners) make a centrally symmetric hexagon, every member', 'this study, area 7a')
STEP['pentagon prism type 5'] = ('plane tiling: type 5 pentagon', 'generic member, standard tiling: the only convex union of up to 60 tiles is the single tile', 'this study, area 7a')
STEP['pentagon prism types 6 to 9'] = ('to check', 'to check: the tilings of types 6 to 9 were not built in area 7a', '')
STEP['pentagon prism, symmetric type 2'] = ('to check', 'to check: a symmetric member is special; whether it has c = e (then it groups by fours) was not read off the Part III build', '')
STEP['pentagon prism'] = ('to check', 'to check: the row does not state the pentagon type (types 1, 3, 4 lead to the hexagonal prism; generic 2 and 5 to their own plane tiling)', '')
STEP['hexagon prism type 1'] = ('plane tiling: type 1 hexagon', 'generic member: the only convex union of up to 40 tiles is the single tile; the centrally symmetric members are themselves Fedorov hexagonal prisms', 'this study, area 7')
STEP['hexagon prism type 2'] = ('plane tiling: type 2 hexagon', 'generic member: the only convex union of up to 40 tiles is the single tile', 'this study, area 7')
STEP['8-v'] = ('Fedorov: rhombic dodecahedron', '1/6 of the rhombic dodecahedron stretched along a threefold axis: six congruent copies about its centre, every stretch (Lemma V1)', 'this study, area 7')
STEP['sommerville’s tetrahedron no. 1'] = ('Fedorov: rhombic dodecahedron', '1/24: the 24 images about a corner make the rhombic dodecahedron (Lemma S1)', 'this study, area 7')
STEP['5-v'] = ('sommerville’s tetrahedron no. 1', '1/2 (cut midway between its two long edges)', 'Part I')
STEP['special 5-iv (two of sommerville’s tetrahedra no. 1)'] = ('sommerville’s tetrahedron no. 1', 'join of two (Part I build, not rebuilt in area 7)', 'Part I')
STEP['cube’s centre pyramid (a special 5-iii)'] = ('cube', '1/6: six about the centre make the cube (Lemma C1)', 'this study, area 7')
STEP['parallelepiped'] = ('Fedorov: parallelepiped', 'is', '')
STEP['trapezoidal prism'] = ('trapezoid prism', 'is', '')
STEP['triangular prism (one 120° screw period of the column)'] = ('triangular prism', 'is', 'Part I')
STEP['5-xii'] = ('triangular prism (one 120° screw period of the column)', '1/3', 'Part I')
STEP['five-faced space-filler 5-xii'] = ('5-xii', 'is', '')
STEP['doubly truncated rhombic prism'] = ('to check', 'to check: Part I build not re-read in area 7 (expected: a part of a rhombic prism)', '')
STEP['symmetric tetrahedron of goldberg’s first family'] = ('to check', 'to check: expected 1/3 of a triangular prism (Goldberg 1974, first family); not rebuilt in area 7', '')
STEP['ten-of-diamonds'] = ('to check', 'to check: no convex pair by a point reflection or a mirror in a face (28 Dec); unions of three or more in its tiling were not searched (needs the three-dimensional union search)', '')
STEP['hexagon prism, symmetric type 1'] = ('to check', 'to check: a mirror-symmetric member is special; whether it or a union of copies is a parallelogon was not read off the Part IV build', '')
STEP['hexagon prism, symmetric type 2'] = ('to check', 'to check: a mirror-symmetric member is special; not read off the Part IV build', '')
STEP['symmetric 8-ii'] = ('hexagon prism, symmetric type 2', 'is', '')
PENTA = {'7-II': 2, '7-III': 3, '7-IV': 4, '7-V': 5, '7-III-s': 3, '7-III-s-0': 3, '7-IV-s': 4, '7-I-s': 1, '13-I': 4, '13-I-0': 4, '14-VIII': 4}
C = json.load(open(os.path.join(HERE, '..', 'goldberg-concordance.json')))
C['7-I']['parent'] = 'pentagon prism type 1'; C['12-I']['parent'] = 'pencil cube'; C['12-IV']['parent'] = 'rhombic dodecahedron'
for k, first in SYM.items():
    if k in C and not C[k]['parent']: C[k]['parent'] = first; C[k]['fraction'] = 'built from'
    elif k not in C: C[k] = dict(symbol=k, part='1979' if k[:2] in ('13', '14', '16') else '?', construction=first, fraction='built from', parent=first, printed=None, lean=None, siblings=[])
for k, t in PENTA.items(): C[k]['parent'] = 'pentagon prism type %d' % t
for k in ('7-VI', '7-VII', '7-VIII', '7-IX', '7-IX-s', '7-IX-s-0'): C[k]['parent'] = 'pentagon prism types 6 to 9'
for k in ('7-II-s', '7-II-s-0'): C[k]['parent'] = 'pentagon prism, symmetric type 2'
for k in ('8-I-s', '8-I-s-0'): C[k]['parent'] = 'hexagon prism, symmetric type 1'
C['8-II-s-0']['parent'] = 'hexagon prism, symmetric type 2'
C['14-V']['note'] = 'Fable area 2 (29 Dec 2026, exact): true row faces 0,0,6,4,4,0 (6 hexagons, 4 pentagons, 4 quadrilaterals), 36 edges, 24 corners of degree three; the printed 32 edges and 20 corners are wrong. Chiral (four proper symmetries). 14-V-0: 4 hexagons, 6 quadrilaterals, 4 triangles, 30 edges, 18 corners (6 of degree four, 12 of degree three).'
C['13-II']['note'] = 'Fable area 2 (29 Dec 2026, exact): true row faces 0,0,2,4,7,0 (2 hexagons, 4 pentagons, 7 quadrilaterals, as his text), 30 edges, vertices 0,0,3,16; the printed row (2, 6, 5; 31 edges; 0,0,0,10) is wrong. 13-II-0: 2 hexagons, 9 quadrilaterals, 2 triangles, 27 edges, 16 corners (6 of degree four, 10 of degree three).'
C['13-IV']['note'] = 'Fable area 2 (29 Dec 2026, exact): half of 14-IV by the vertical plane of Fig. 8 through the prism axis; face sizes 10,7,7,6,6,5,5,4,4,3,3,3,3 = the printed eight entries 1,0,0,2,2,2,2,4 read as decagons down to triangles (row right, table heading too short); 33 edges, 22 corners of degree three.'
C['13-IV']['fraction'] = '1/2'; C['13-IV']['parent'] = '14-IV'; C['13-IV']['construction'] = '1/2 of 14-IV (double Fejes Toth cell)'
STEP['14-iv'] = ('Fedorov: hexagonal prism', 'two layers of hexagonal prisms, Fejes Toth ends', 'Goldberg 1979')
C['12-X']['note'] = 'Fable area 4 (29 Dec 2026): fills space for every inner point P and every 0 < d <= L (layer proof; exact certificate at five members, fa4_12x.py). Off the medians it is not a union of 7-XXIX (Part VII), so the parent named here holds for the members on the medians only.'
C['10-VI'] = dict(symbol='10-VI', part='VI', construction='two opposite-hand 7-XIII (Goldberg); a solid with this row is 1/6 of 16-I', fraction='1/6', parent='16-I', printed=[19, '244-56'], lean=None, siblings=[],
                  note='Fable area 5 (29 Dec 2026, exact): the cone over a cube face cuts 16-I into six congruent parts of formula 244-56, 19 edges; each is two mirror-image twelfths 52-26. Row and structure match; identity with Goldberg\'s metric family (two 7-XIII) not established.')
out = {}
for sym, r in C.items():
    if not r['parent']: continue
    ch = chain(r['parent']); r['root_chain'] = ch; out[sym] = ch
json.dump(C, open(os.path.join(HERE, '..', 'goldberg-concordance.json'), 'w'), indent=1, ensure_ascii=False)
roots = {}
for sym, ch in out.items(): roots.setdefault(ch[-1], []).append(sym)
for k, v in sorted(roots.items(), key=lambda x: -len(x[1])): print(f'{len(v):3d}  {k}: {", ".join(v[:14])}{" ..." if len(v) > 14 else ""}')
print('symbols without a parsed parent (chains to add from their own constructions):', sum(1 for r in C.values() if not r['parent']))
