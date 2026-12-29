"""Sphere cells (29 Dec 2026): the exact cell decomposition of the sphere of directions by great circles.

Purpose: one routine for every question of the form "a combinatorial structure depends on a direction (or on a point of the
sphere) only through the signs of finitely many linear forms n_i . x". The cells of the arrangement of the great circles
n_i . x = 0 are exactly the sets on which all those signs are constant: open cells (dimension 2), arcs (1), vertices (0).
The routine returns every cell of every dimension with its sign vector and one exact sample point, and groups the cells into
orbits under a symmetry group that permutes the circles.

Exactness: only +, -, * of the coordinates and an exact sign function supplied by the caller (Fractions, a + b sqrt(d), or a
number field with certified signs). No floats. Every vertex is +-(n_i x n_j) for two of the given normals, brought to a
canonical positive multiple by `norm`, so numbers do not grow with the number of circles.

Method: three independent circles cut the sphere into 8 triangles; every further circle splits each convex cell it crosses.
Controls built in (assert): all cells have different sign vectors, each open cell has no zero sign, each arc exactly one
circle (or one bundle of equal circles), and Euler V - E + F = 2 on the whole sphere.

Used by: studies/2026-12-28-archimedean-stretches (stretch directions, scripts/stretch_cells.py) and
studies/2026-12-28-goldberg-division-atlas (position of the free corner, scripts/dc_cells.py). The same file in both.
With Claude (Anthropic)."""
from fractions import Fraction as Fr
import math


def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def neg(a): return (-a[0], -a[1], -a[2])
def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def sgn_rat(x): return (x > 0) - (x < 0)


def norm_rat(v):
    """primitive integer vector on the ray of a rational vector"""
    v = [Fr(x) for x in v]; L = 1
    for x in v: L = L * x.denominator // math.gcd(L, x.denominator)
    w = [int(x * L) for x in v]; g = math.gcd(math.gcd(abs(w[0]), abs(w[1])), abs(w[2]))
    return tuple(x // g for x in w)


def norm_field(sgn):
    """canonical positive multiple in any ordered field: the first nonzero coordinate becomes +1 or -1"""
    def f(v):
        for x in v:
            s = sgn(x)
            if s:
                return tuple(y / x for y in v) if s > 0 else tuple(-(y / x) for y in v)
        raise ValueError('zero vector')
    return f


class Cells:
    """faces, arcs, verts: lists of dicts with 'sign' (tuple over the circles), 'sample' (exact point of the cell), and for
    faces 'corners' (cyclic), for arcs 'ends' and 'circle'."""
    def __init__(s, normals, faces, arcs, verts): s.normals, s.faces, s.arcs, s.verts = normals, faces, arcs, verts
    def all(s): return [(2, c) for c in s.faces] + [(1, c) for c in s.arcs] + [(0, c) for c in s.verts]
    def counts(s): return len(s.verts), len(s.arcs), len(s.faces)


def arrangement(normals, sgn=sgn_rat, norm=norm_rat, keep=None, whole=True, sdot=None):
    """normals: 3-vectors, no two parallel. keep: {circle index: +1 or -1}: only the cells on that closed side are followed
    (then the result is the arrangement inside a convex region, and the Euler control is skipped).
    sdot(a, b): optional exact sign of a . b (a caller with a number field can pass a filtered version: a float value far from
    zero by a proved margin decides, anything else goes to the exact field); default sgn(dot(a, b))."""
    m = len(normals); keep = keep or {}
    if sdot is None: sdot = lambda a, b: sgn(dot(a, b))
    cache = {}
    def sv(v, i):
        k = (v, i)
        if k not in cache: cache[k] = sdot(normals[i], v)
        return cache[k]
    # seed: three independent normals (the kept ones first, so that the region is cut out early)
    order = sorted(range(m), key=lambda i: (i not in keep, i)); seed = None
    for a in range(m):
        for b in range(a + 1, m):
            for c in range(b + 1, m):
                i, j, k = order[a], order[b], order[c]
                if sdot(normals[i], cross(normals[j], normals[k])) != 0: seed = (i, j, k); break
            if seed: break
        if seed: break
    if seed is None: raise ValueError('the normals do not span space (a pencil of circles): not handled')
    i, j, k = seed
    def ray(a, b, c, s):       # the point of circles b and c on the side s of circle a
        v = norm(cross(normals[b], normals[c])); return v if sv(v, a) == s else norm(neg(v))
    cells = []
    for si in (1, -1):
        for sj in (1, -1):
            for sk in (1, -1):
                if keep.get(i, si) != si or keep.get(j, sj) != sj or keep.get(k, sk) != sk: continue
                ri, rj, rk = ray(i, j, k, si), ray(j, k, i, sj), ray(k, i, j, sk)
                cells.append([(ri, k), (rj, i), (rk, j)])       # edge ri -> rj lies on circle k, and so on
    for l in order:
        if l in seed: continue
        new = []; want = keep.get(l, 0)
        for cell in cells:
            S = [sv(v, l) for v, _ in cell]
            if all(x >= 0 for x in S):
                if want >= 0: new.append(cell)
                continue
            if all(x <= 0 for x in S):
                if want <= 0: new.append(cell)
                continue
            pos, ng = [], []; n = len(cell)
            for t in range(n):
                (a, c), (b, _) = cell[t], cell[(t + 1) % n]; sa, sb = S[t], S[(t + 1) % n]
                x = None
                if sa * sb < 0:
                    x = norm(cross(normals[c], normals[l])); ref = sdot(normals[c], cross(a, b))
                    if not (sdot(normals[c], cross(a, x)) == ref and sdot(normals[c], cross(x, b)) == ref):
                        x = norm(neg(x))
                        assert sdot(normals[c], cross(a, x)) == ref and sdot(normals[c], cross(x, b)) == ref, 'crossing not on the edge'
                for side, lst in ((1, pos), (-1, ng)):
                    ta, tb = sa * side, sb * side
                    if ta > 0: lst.append((a, c))
                    elif ta == 0: lst.append((a, c if tb > 0 else l))
                    if x is not None: lst.append((x, l if ta > 0 else c))
            assert len(pos) >= 3 and len(ng) >= 3
            if want >= 0: new.append(pos)
            if want <= 0: new.append(ng)
        cells = new
    def svec(p): return tuple(sdot(nv, p) for nv in normals)
    faces = []; arcs = {}; verts = {}
    for cell in cells:
        p = cell[0][0]
        for v, _ in cell[1:]: p = add(p, v)
        s = svec(p); assert all(s), 'open cell with a zero sign'
        faces.append(dict(sign=s, sample=p, corners=[v for v, _ in cell], circles=[c for _, c in cell]))
        n = len(cell)
        for t in range(n):
            (a, c), (b, _) = cell[t], cell[(t + 1) % n]
            if a not in verts: verts[a] = dict(sign=tuple(sv(a, i) for i in range(m)), sample=a)
            key = frozenset((a, b))
            if key not in arcs:
                q = add(a, b); sq = svec(q)
                assert sq[c] == 0 and sum(1 for x in sq if x == 0) == 1, 'arc on a second circle'
                arcs[key] = dict(sign=sq, sample=q, ends=(a, b), circle=c)
    assert len({f['sign'] for f in faces}) == len(faces), 'two open cells with one sign vector'
    assert len({a['sign'] for a in arcs.values()}) == len(arcs) and len({v['sign'] for v in verts.values()}) == len(verts)
    if not keep and whole:
        assert len(verts) - len(arcs) + len(faces) == 2, ('Euler fails', len(verts), len(arcs), len(faces))
    return Cells(normals, faces, list(arcs.values()), list(verts.values()))


def circle_action(normals, images, sgn=sgn_rat):
    """for a linear map given by the images g.n_i of the normals: the permutation with signs, [(j, s)] with g.n_i = s * (positive
    multiple of n_j). The map must permute the circles."""
    out = []
    for w in images:
        hit = None
        for j, nv in enumerate(normals):
            c = cross(w, nv)
            if sgn(c[0]) == 0 and sgn(c[1]) == 0 and sgn(c[2]) == 0: hit = (j, sgn(dot(w, nv))); break
        if hit is None: raise ValueError('the map does not permute the circles')
        out.append(hit)
    return out


def orbits(cells, actions):
    """group the cells of every dimension into orbits. actions: one list [(j, s)] per group element (circle_action); the
    image of a cell with sign vector sigma has sign s_i * sigma_i at place j. Returns a list of orbits, each a dict with
    dim, rep (the cell with the smallest sign vector), size, stab (number of group elements fixing the cell as a set)."""
    index = {}
    for d, c in cells.all(): index[c['sign']] = (d, c)
    seen = set(); out = []
    for d, c in cells.all():
        if c['sign'] in seen: continue
        orb = set(); stab = 0
        for act in actions:
            t = [0] * len(act)
            for i, (j, s) in enumerate(act): t[j] = s * c['sign'][i]
            t = tuple(t); assert t in index, 'image of a cell is not a cell: the group does not preserve the arrangement'
            orb.add(t); stab += (t == c['sign'])
        seen |= orb; rep = min(orb)
        out.append(dict(dim=d, rep=index[rep][1], size=len(orb), stab=stab, members=orb))
    return out
