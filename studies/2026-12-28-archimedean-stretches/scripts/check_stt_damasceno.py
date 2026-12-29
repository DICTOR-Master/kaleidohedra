"""Exact check: is the tiling of Damasceno, Engel, Glotzer (ACS Nano 6 (2012) 609; arXiv 1109.1323, Table S1) a tiling by the
same solid as caps row 50 (U)?  Purpose: prior art for row 50.  Fractions only; imports no study script.
Table S1 (as printed): STT corners v1..v12 = (4,2,2),(2,4,2),(2,2,4),(4,-2,-2),(2,-2,-4),(2,-4,-2),(-2,4,-2),(-2,2,-4),(-4,2,-2),
(-2,-2,4),(-2,-4,2),(-4,-2,2); lattice b1=(6,-2,-4), b2=(-2,-6,4), b3=(-6,2,-4); particle 1 at (2,1,1), orientation quaternion
(1,0,0,0); particle 2 at (-2,-1,-1), orientation (cos pi/4, sin pi/4, 0, 0) = quarter turn about x.
Steps: (1) Table S1 corners = U's corners (permutations of (4,2,2), even number of minus signs) as sets, no motion needed.
(2) Halve everything (honeycomb edge sqrt2, vertices = integer points of even sum), shift by -(1,1/2,1/2) so that particle 1 sits
at the origin; every copy is then a union of honeycomb cells; reduce the cells mod L; every cell class of R^3/L must be hit once.
(3) Controls that must fail: particle 2 not rotated; particle 2 shifted by (1,1,0) (half frame)."""
import itertools
from fractions import Fraction as Fr

def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def mul(c, a): return tuple(c * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))

OK = True
def check(label, ok):
    global OK
    print(('  ok    ' if ok else '  FAIL  ') + label)
    OK = OK and ok

S1 = [(4,2,2),(2,4,2),(2,2,4),(4,-2,-2),(2,-2,-4),(2,-4,-2),(-2,4,-2),(-2,2,-4),(-4,2,-2),(-2,-2,4),(-2,-4,2),(-4,-2,2)]
U = sorted({tuple(a*b for a, b in zip(p, s)) for p in itertools.permutations((4,2,2))
            for s in itertools.product((1,-1), repeat=3) if s.count(-1) % 2 == 0})
check(f'(1) Table S1 corners = U corners (12 = {len(U)}), identical sets', sorted(S1) == U and len(set(S1)) == 12)

def facets(pts):
    F = set()
    for i, j, k in itertools.combinations(range(len(pts)), 3):
        n = cross(sub(pts[j], pts[i]), sub(pts[k], pts[i]))
        if n == (0, 0, 0): continue
        d = dot(n, pts[i]); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = mul(-1, n), -d
        else: continue
        g = max(abs(x) for x in n); F.add((tuple(Fr(x, 1)/g for x in n), Fr(d)/g))
    return list(F)

def vol(pts):
    # volume via the facet list: sum over facets of (1/3) * area-weighted distance, done by fan triangulation from the centroid
    F = facets(pts); c = mul(Fr(1, len(pts)), tuple(sum(p[t] for p in pts) for t in range(3))); v = Fr(0)
    for n, d in F:
        on = [p for p in pts if dot(n, p) == d]
        m = mul(Fr(1, len(on)), tuple(sum(p[t] for p in on) for t in range(3)))
        a0 = sub(on[0], m); b0 = cross(n, a0)
        def ang(p):
            w = sub(p, m); x, y = dot(w, a0), dot(w, b0)
            return (0, -x/(abs(x)+abs(y))) if (y > 0 or (y == 0 and x > 0)) else (1, x/(abs(x)+abs(y)))
        on.sort(key=ang)
        for a, b in zip(on, on[1:] + on[:1]):
            v += abs(det3(sub(m, c), sub(a, c), sub(b, c))) / 6
    return v

def rotx(p): return (p[0], -p[2], p[1])   # quaternion (cos pi/4, sin pi/4, 0, 0): +90 degrees about x
half = lambda p: mul(Fr(1, 2), p)
Uh = [half(p) for p in U]
check(f'vol(U) = {vol(U)} = 160 (60 tetrahedra of edge 2 sqrt2, 8/3 each)', vol(U) == 160)
L = [half(b) for b in [(6,-2,-4), (-2,-6,4), (-6,2,-4)]]
D = det3(*L)
print(f'  lattice (half frame) {L}, det {D}; FCC index {abs(D)/2}; Table S1 det (full frame) {det3((6,-2,-4),(-2,-6,4),(-6,2,-4))} = 2 vol(U)')
shift = half((-2, -1, -1))
P1 = [add(half(add(p, (2,1,1))), shift) for p in U]
P2 = [add(half(add(rotx(p), (-2,-1,-1))), shift) for p in U]

def cells_in(pts):
    F = facets(pts); inside = lambda q: all(dot(n, q) <= d for n, d in F)
    lo = [min(p[t] for p in pts) for t in range(3)]; hi = [max(p[t] for p in pts) for t in range(3)]
    out = []
    for i, j, k in itertools.product(*[range(int(lo[t]) - 2, int(hi[t]) + 2) for t in range(3)]):
        cube = [(i+a, j+b, k+c) for a, b, c in itertools.product((0, 1), repeat=3) if (i+a+j+b+k+c) % 2 == 0]
        if all(inside(q) for q in cube): out.append(('T', (Fr(2*i+1, 2), Fr(2*j+1, 2), Fr(2*k+1, 2)), Fr(1, 3)))
        if (i+j+k) % 2 == 1:
            octa = [(i + s*(t == 0), j + s*(t == 1), k + s*(t == 2)) for t in range(3) for s in (1, -1)]
            if all(inside(q) for q in octa): out.append(('O', (Fr(i), Fr(j), Fr(k)), Fr(4, 3)))
    return out

def red(c, L, D):
    lam = [det3(*[c if j == i else L[j] for j in range(3)]) / D for i in range(3)]
    return tuple(x - (x.numerator // x.denominator) for x in lam)

def run(label, copies, L, expect):
    D = det3(*L); n = abs(D) / 2
    fcc = lambda v: all(Fr(x).denominator == 1 for x in v) and sum(v) % 2 == 0
    aligned = all(fcc(v) for v in L) and all(all(fcc(p) for p in C) for C in copies)
    counts = {}; vols = []
    for C in copies:
        cl = cells_in(C); vols.append((len(cl), sum(x[2] for x in cl), vol(C)))
        for kind, c, _ in cl:
            key = (kind, red(c, L, D)); counts[key] = counts.get(key, 0) + 1
    allc = set(); span = [sum(abs(v[t]) for v in L) for t in range(3)]
    for i, j, k in itertools.product(*[range(-int(span[t]) - 2, int(span[t]) + 2) for t in range(3)]):
        allc.add(('T', red((Fr(2*i+1, 2), Fr(2*j+1, 2), Fr(2*k+1, 2)), L, D)))
        if (i+j+k) % 2: allc.add(('O', red((Fr(i), Fr(j), Fr(k)), L, D)))
    nT = sum(1 for c in allc if c[0] == 'T'); nO = len(allc) - nT
    mult = sorted(set(counts.values())); missed = len(allc - set(counts)); extra = len(set(counts) - allc)
    unions = all(v[1] == v[2] for v in vols)
    tiling = aligned and unions and nT == 2*n and nO == n and missed == 0 and extra == 0 and mult == [1]
    print(f'  -- {label}: index {n}; corners and periods on the honeycomb: {aligned}; copies (cells, cell volume, own volume) {vols}')
    print(f'     classes {nT} T (2n) + {nO} O (n); hit {len(counts)}, multiplicities {mult}, missed {missed}, outside {extra}')
    check(f'{label}: ' + ('exact tiling' if tiling else 'NOT a tiling'), tiling == expect)
    return tiling

print('(2) Table S1 packing, half frame, shifted by -(1,1/2,1/2)')
run('Damasceno-Engel-Glotzer Table S1', [P1, P2], L, True)
negP1 = sorted(mul(-1, p) for p in P1)
s = sub(negP1[0], sorted(P2)[0])
check(f'particle 2 = point reflection of particle 1 + {s} (so the pair is one copy of U and one of -U, as in tile_search_tetoct.py)',
      sorted(add(p, s) for p in P2) == negP1)
print('(3) controls (must fail)')
run('control A: particle 2 not rotated', [P1, [add(half(add(p, (-2,-1,-1))), shift) for p in U]], L, False)
run('control B: particle 2 shifted by (1,1,0)', [P1, [add(p, (1,1,0)) for p in P2]], L, False)
print('FINAL ' + ('ok' if OK else 'FAILED'))
