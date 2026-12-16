"""The atom cells of the tetrahedral stackings, EXACT (DICTO 16 Dec R2: "exact maths across the board"). Points in the frame
p = (u, v*sqrt3, w*sqrt6) with u, v, w rational: then every dot product u u' + 3 v v' + 6 w w' is rational and the Voronoi cell (the
half-spaces 2 p.n <= n.n for the neighbours n) is computed in Fractions. Close-packed sites: A (0, 0), B (1/2, 1/6), C (1, 1/3) in (u, v)
(that is y = sqrt3/6, sqrt3/3); bond B = sqrt(3/8) = sqrt6/4, so w = 1/4 per bond and 1/3 per double layer (4B/3 = sqrt6/3).
For each c/h word: each kind of atom's cell: faces by sides, which neighbours (bond or not), the volume (must equal the volume per
atom, the control: sqrt6/... computed exactly as (area of the layer cell sqrt3/2) x (height per atom sqrt6/6)), and the cell's shape
compared with the floating survey (four shapes). With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from collections import Counter
SITE = {0: (Fr(0), Fr(0)), 1: (Fr(1, 2), Fr(1, 6)), 2: (Fr(1), Fr(1, 3))}
def dot(a, b): return a[0] * b[0] + 3 * a[1] * b[1] + 6 * a[2] * b[2]
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def layers(word, nl):
    seq = [word[k % len(word)] for k in range(nl)]; p, s = [0], 1
    for k in range(1, nl):
        if seq[k - 1] == 'h': s = -s
        p.append((p[-1] + s) % 3)
    return seq, p
def atoms_near(word, k0, upper):
    nl = 2 * len(word) + 8; seq, p = layers(word, nl); k0 += len(word) + 4
    P = []
    for k in range(k0 - 3, k0 + 4):
        z = Fr(k - k0, 3); x0, y0 = SITE[p[k]]
        for i in range(-3, 4):
            for j in range(-3, 4):
                u = x0 + i + Fr(j, 2); v = y0 + Fr(j, 2)        # a1 = (1, 0), a2 = (1/2, sqrt3/2) -> v + 1/2
                for dz in (Fr(0), Fr(1, 4)): P.append((u, v, z + dz))
    c = (SITE[p[k0]][0], SITE[p[k0]][1], Fr(1, 4) if upper else Fr(0))
    return seq[k0], c, [q for q in P if q != c and dot(sub(q, c), sub(q, c)) <= Fr(9, 4)]
def solve3(A, b):
    # A rows in (u, v, w) with the weighted dot: plane n.x = b means n0 u + 3 n1 v + 6 n2 w = b
    M = [[A[i][0], 3 * A[i][1], 6 * A[i][2], b[i]] for i in range(3)]
    for c in range(3):
        piv = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if piv is None: return None
        M[c], M[piv] = M[piv], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def cell(c, nbrs):
    H = [(sub(n, c), dot(sub(n, c), sub(n, c)) / 2) for n in nbrs]      # x.d <= |d|^2/2 relative to c
    V = set()
    for (i, (a, ba)), (j, (b_, bb)), (k, (d, bd)) in itertools.combinations(enumerate(H), 3):
        x = solve3([a, b_, d], [ba, bb, bd])
        if x is None: continue
        if all(dot(x, h) <= bh for h, bh in H): V.add(x)
    faces = {}
    for idx, (h, bh) in enumerate(H):
        on = [x for x in V if dot(x, h) == bh]
        if len(on) >= 3: faces[idx] = on
    return V, faces, H
def volume(V, faces, H):
    # sum over faces of (1/3) * dist * area, in the weighted metric; area via fan from the face centroid with true cross products
    import math
    tot = 0.0
    for idx, on in faces.items():
        h, bh = H[idx]
        P = [(float(x[0]), float(x[1]) * math.sqrt(3), float(x[2]) * math.sqrt(6)) for x in on]
        n = (float(h[0]), float(h[1]) * math.sqrt(3), float(h[2]) * math.sqrt(6)); ln = math.sqrt(sum(t * t for t in n)); n = tuple(t / ln for t in n)
        g = tuple(sum(p[i] for p in P) / len(P) for i in range(3))
        e1 = tuple(P[0][i] - g[i] for i in range(3)); e2 = (n[1]*e1[2]-n[2]*e1[1], n[2]*e1[0]-n[0]*e1[2], n[0]*e1[1]-n[1]*e1[0])
        P.sort(key=lambda p: math.atan2(sum((p[i]-g[i])*e2[i] for i in range(3)), sum((p[i]-g[i])*e1[i] for i in range(3))))
        area = 0.0
        for a, b in zip(P, P[1:] + P[:1]):
            u = tuple(a[i]-g[i] for i in range(3)); w = tuple(b[i]-g[i] for i in range(3))
            cr = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0]); area += math.sqrt(sum(t*t for t in cr)) / 2
        tot += area * float(bh) / ln / 3
    return tot
import math
VOL_ATOM = (math.sqrt(3) / 2) * (math.sqrt(6) / 3) / 2      # layer cell area x double-layer height / 2 atoms
def words_upto(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if n > 1 and any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
words = words_upto(int(sys.argv[1]) if len(sys.argv) > 1 else 2)
shapes = Counter(); ok = True
for w in words:
    vols = []
    for k0 in range(len(w)):
        for up in (False, True):
            lt, c, nb = atoms_near(w, k0, up)
            V, F, H = cell(c, nb)
            sides = Counter(len(on) for on in F.values())
            bonds = sum(1 for idx in F if dot(H[idx][0], H[idx][0]) == Fr(3, 8))
            vol = volume(V, F, H)
            vols.append(vol); good = abs(vol - VOL_ATOM) < 1e-9
            key = (tuple(sorted(sides.items())), bonds); shapes[key] += 1
            print(f'{w} layer {k0} ({lt}) {"upper" if up else "lower"}: faces {dict(sorted(sides.items()))} total {sum(sides.values())}, bond faces {bonds}, corners {len(V)}, volume {vol:.12f} ', flush=True)
    avg = sum(vols) / len(vols); ok &= abs(avg - VOL_ATOM) < 1e-9
    print(f'   {w}: the cells of one period fill its volume: mean {avg:.12f} vs per atom {VOL_ATOM:.12f}', flush=True)
print('cell shapes found (faces by sides, bond faces): count of atoms', dict(shapes))
c16 = any(k == (((3, 12), (6, 4)), 4) for k in shapes)
print('control: the c cell is the 16-I (12 triangles, 4 hexagons on the 4 bonds):', c16, '; the cells of every period fill its volume:', ok)
print('FINAL ok (cells exact in Fractions; volumes checked in floats)' if ok and c16 else 'FINAL FAIL')
