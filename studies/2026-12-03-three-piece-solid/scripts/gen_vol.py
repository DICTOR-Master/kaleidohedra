#!/usr/bin/env python3
"""Generate ThreeVol.lean: the volume of the three-heptahedra solid (Theorem 5 (a) of paper #127).

Reads the 15 leaves of `solidH_sub_hull` in ThreeGen.lean (the cone from corner 0 over the faces not containing it, each
face fanned: 14 tetrahedra), and writes
* `tetC` (the corners of each tetrahedron), `solidH_sub_tets` (the same decision tree, each leaf naming its tetrahedron);
* `sepN`, `sepE`: for each ordered pair of distinct tetrahedra an integer plane `n . x = e` with the first on the side `<= e`
  and the second on the side `>= e` (a face plane of one of them, or the plane through an edge of each);
* asserts that the determinants are nonzero and sum (in absolute value) to 10368 = 6 * 1728.
Exact integer arithmetic only.  Usage: gen_vol.py ThreeGen.lean ThreeVol.lean
"""
import re, sys, itertools

C = [(-9,-3,3),(-9,3,-3),(-7,-7,5),(-7,5,-7),(-3,-9,3),(-3,-3,9),(-3,3,-9),(-3,9,-3),(3,-9,-3),(3,-3,-9),(3,3,9),(3,9,3),(5,-7,-7),(9,-3,-3),(9,3,3)]
sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det(a, b, c): return dot(a, cross(b, c))

src = open(sys.argv[1]).read()
start = src.index('theorem solidH_sub_hull')
end = src.index('theorem corner_ext_0')
body = src[start:end]
lines = body.split('\n')
tets, out = [], []
pat = re.compile(r'exact hull_of4 _ \(Set\.mem_range_self (\d+)\) \(Set\.mem_range_self (\d+)\) \(Set\.mem_range_self (\d+)\) \(Set\.mem_range_self (\d+)\) (.*) \(by linarith\) \(by linarith\) \(by linarith\) \(by linarith\) \(by ring\) \(by ext <;> simp \[solidCorner\] <;> ring\)$')
for ln in lines:
    m = pat.search(ln)
    if m:
        q = tuple(int(m.group(i)) for i in range(1, 5))
        if q not in tets: tets.append(q)
        k = tets.index(q)
        ln = ln[:m.start()] + f'exact ⟨{k}, tetS_of {k} {m.group(5)} (by linarith) (by linarith) (by linarith) (by linarith) (by ring) (by ext <;> simp [tetC, solidCorner] <;> ring)⟩'
    out.append(ln)
tree = '\n'.join(out).rstrip() + '\n'
assert len(tets) == 14, len(tets)
dets = [det(sub(C[t[1]], C[t[0]]), sub(C[t[2]], C[t[0]]), sub(C[t[3]], C[t[0]])) for t in tets]
assert all(d != 0 for d in dets) and sum(abs(d) for d in dets) == 10368, dets

def sides(n, e, A, B):
    return all(dot(n, C[a]) <= e for a in A) and all(dot(n, C[b]) >= e for b in B)
def find(A, B):
    cands = []
    for T in (A, B):
        for f in itertools.combinations(T, 3):
            cands.append((cross(sub(C[f[1]], C[f[0]]), sub(C[f[2]], C[f[0]])), C[f[0]]))
    for ea in itertools.combinations(A, 2):
        for eb in itertools.combinations(B, 2):
            n = cross(sub(C[ea[1]], C[ea[0]]), sub(C[eb[1]], C[eb[0]]))
            cands.append((n, C[ea[0]]))
    for n, p in cands:
        if n == (0, 0, 0): continue
        for s in (1, -1):
            nn = tuple(s * x for x in n); e = dot(nn, p)
            if sides(nn, e, A, B): return nn, e
    raise SystemExit(f'no separating plane {A} {B}')
N = [[(0,0,0)]*14 for _ in range(14)]; E = [[0]*14 for _ in range(14)]
for i in range(14):
    for j in range(14):
        if i != j: N[i][j], E[i][j] = find(tets[i], tets[j])
fmtv = lambda v: f'({v[0]}, {v[1]}, {v[2]})'
tetC = 'def tetC : Fin 14 → Fin 4 → Fin 15 :=\n  ![' + ', '.join('![' + ', '.join(map(str, t)) + ']' for t in tets) + ']'
sepN = 'def sepN : Fin 14 → Fin 14 → ℤ × ℤ × ℤ :=\n  ![' + ',\n    '.join('![' + ', '.join(fmtv(v) for v in row) + ']' for row in N) + ']'
sepE = 'def sepE : Fin 14 → Fin 14 → ℤ :=\n  ![' + ',\n    '.join('![' + ', '.join(map(str, row)) + ']' for row in E) + ']'
tree = tree.replace('theorem solidH_sub_hull', 'theorem solidH_sub_tets').replace(
    "((x, y, z) : P) ∈ convexHull ℝ (Set.range solidCorner) := by", "∃ i, ((x, y, z) : P) ∈ tetS i := by")
tmpl = open(sys.argv[3]).read() if len(sys.argv) > 3 else None
res = tmpl.replace('@@TETC@@', tetC).replace('@@TREE@@', tree).replace('@@SEPN@@', sepN).replace('@@SEPE@@', sepE)
open(sys.argv[2], 'w').write(res)
print('tets', tets); print('dets', dets, sum(abs(d) for d in dets))
