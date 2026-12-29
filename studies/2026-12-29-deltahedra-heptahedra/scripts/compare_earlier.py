"""Controls against the stored terms of the 24 Dec study (studies/2026-12-24-heptahedra-shell-distances/results/counts.json):
the tetrahedron, octahedron and icosahedron builds recomputed here must give the same pieces, corners and distinct distances per
whole shell.  Also two observations on the new distance sequences.  File reads only.  Writes ../results/compare-earlier.log."""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(HERE, '..', 'results')
c = json.load(open(os.path.join(HERE, '..', '..', '2026-12-24-heptahedra-shell-distances', 'results', 'counts.json')))
g = json.load(open(os.path.join(R, 'geometry.json')))
cc = json.load(open(os.path.join(R, 'counts.json')))
L = []
ok = True
for a in ('tetrahedron', 'octahedron', 'icosahedron'):
    d = g[a]['distinct_distances_per_whole_shell']
    t = (c[a]['dist'][:len(d)] == d, c[a]['corners'][:41] == cc[a]['corners_per_whole_shell'][:41], c[a]['pieces'][:41] == cc[a]['pieces_per_whole_shell'][:41])
    ok &= all(t)
    L.append('%s: distances (whole shells 0..%d) %s, corners (0..40) %s, pieces (0..40) %s' % (a, len(d) - 1, *['equal' if x else 'DIFFERENT' for x in t]))
# control that must fail: the octahedron's terms are not the tetrahedron's
bad = c['octahedron']['corners'][:41] == cc['tetrahedron']['corners_per_whole_shell'][:41]
ok &= not bad
L.append('control (must differ): 24 Dec octahedron corners against the tetrahedron recount: %s' % ('equal' if bad else 'different'))
D = c['dodecahedron']['dist'][:25]
P = g['pentagonal bipyramid (J13)']['distinct_distances_per_whole_shell']
L.append('observation: pentagonal bipyramid distances equal the 24 Dec dodecahedron terms at n = %s and differ at n = %s (of 0..24)' % ([i for i in range(25) if D[i] == P[i]], [i for i in range(25) if D[i] != P[i]]))
A = g['triaugmented triangular prism (J51)']['distinct_distances_per_whole_shell']
B = g['gyroelongated square bipyramid (J17)']['distinct_distances_per_whole_shell']
L.append('observation: J51 and J17 distances differ only at n = %s (of 0..24)' % [i for i in range(25) if A[i] != B[i]])
L.append('FINAL ' + ('ok' if ok else 'FAIL'))
open(os.path.join(R, 'compare-earlier.log'), 'w').write('\n'.join(L) + '\n')
print('\n'.join(L))
