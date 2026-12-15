"""Exact check of step 1 (faces up to similarity), 16 Dec 2026. A DICTO Heptahedron is the tetrahedron (O kept; X, Y, Z cut at 1/3),
so its faces are fixed by the tetrahedron's triangles: the cut triangle at Z is similar to OXY; the pentagon from OXY (cut at X, Y) is
fixed by OXY with O as its uncut corner; the hexagon from XYZ (all corners cut at 1/3) is fixed by XYZ. Hence two faces of the same
side count are similar iff the underlying triangles are similar (for pentagons, with O matched to O). All in exact arithmetic over
Q(sqrt5) (sympy). With Claude (Anthropic)."""
import itertools, sympy as sp
phi = (1 + sp.sqrt(5)) / 2
def d2(p, q): return sp.radsimp(sp.expand(sum((a - b) ** 2 for a, b in zip(p, q))))
# dodecahedron
DV = [sp.Matrix(v) for v in itertools.product((1, -1), repeat=3)]
for s1, s2 in itertools.product((1, -1), repeat=2):
    for k in range(3):
        w = [0, s1 / phi, s2 * phi]; DV.append(sp.Matrix([w[(i - k) % 3] for i in range(3)]))
n = sp.Matrix([0, phi, 1]); vals = [sp.simplify(n.dot(v)) for v in DV]; top = max(vals, key=float)
F = [v for v, x in zip(DV, vals) if sp.simplify(x - top) == 0]
assert len(F) == 5, len(F)
Fc = sum(F, sp.zeros(3, 1)) / 5
a, b = next((p, q) for p, q in itertools.combinations(F, 2) if sp.simplify(d2(p, q) - 4 / phi ** 2) == 0)
O3 = sp.zeros(3, 1)
TET = {'D': (O3, Fc, a, b),
       'I': (O3, sp.Matrix([0, 1, phi]), sp.Matrix([0, -1, phi]), sp.Matrix([phi, 0, 1])),
       'C': (O3, sp.Matrix([1, 0, 0]), sp.Matrix([1, 1, 1]), sp.Matrix([1, 1, -1])),
       'T': (O3, sp.Matrix([1, 1, 1]), sp.Matrix([1, -1, -1]), sp.Matrix([-1, 1, -1])),
       'O': (O3, sp.Matrix([1, 0, 0]), sp.Matrix([0, 1, 0]), sp.Matrix([0, 0, 1]))}
assert sp.simplify(d2(*TET['I'][1:3]) - 4) == 0 and sp.simplify(d2(TET['I'][1], TET['I'][3]) - 4) == 0
def shape(p, q, r, apex=False):
    s = [d2(q, r), d2(p, r), d2(p, q)]                  # squared sides opposite p, q, r
    if apex:   # O = p fixed: the side opposite O as unit, then the two sides at O in either order
        return [tuple(sp.radsimp(x / s[0]) for x in (s[1], s[2])), tuple(sp.radsimp(x / s[0]) for x in (s[2], s[1]))]
    return [tuple(sp.radsimp(x / perm[0]) for x in perm[1:]) for perm in itertools.permutations(s)]
def same(A, B): return any(all(sp.simplify(x - y) == 0 for x, y in zip(u, v)) for u in A for v in B)
faces = []
for k, (O, X, Y, Z) in TET.items():
    for (P, Q) in ((X, Y), (Y, Z), (Z, X)):
        faces.append((k, 'triangle', shape(O, P, Q))); faces.append((k, 'pentagon', shape(O, P, Q, apex=True)))
    faces.append((k, 'hexagon', shape(X, Y, Z)))
classes = []
for k, kind, sh in faces:
    for c in classes:
        if c[0] == kind and same(c[1], sh): c[2].add(k); break
    else: classes.append([kind, sh, {k}])
print(len(classes), 'face shapes up to similarity (exact)')
for kind, sh, ks in classes: print(f'  {kind:9s} in {"".join(x for x in "DICTO" if x in ks)}')
shared = [(kind, ks) for kind, sh, ks in classes if len(ks) > 1]
print('shared between kinds:', [(kind, ''.join(x for x in 'DICTO' if x in ks)) for kind, ks in shared])
ok = len(shared) == 1 and shared[0][0] == 'hexagon' and shared[0][1] == {'I', 'T', 'O'} and len(classes) == 17
print('FINAL ok' if ok else 'FINAL FAIL (differs from the float result: 17 shapes, only the hexagon shared, by I, T, O)')
