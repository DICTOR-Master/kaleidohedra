"""The eight convex deltahedra (Freudenthal and van der Waerden 1947; Johnson-solid names after Johnson 1966) in exact
coordinates, plus control solids.  Each entry: field, vertices, edge length (an element of the field).
Coordinates of the snub disphenoid: the standard ones (q the positive root of 2x^3 + 11x^2 + 4x - 1, r = sqrt q,
s = sqrt((1-q)/(2q)), t = 2rs; vertices (+-t, r, 0), (0, -r, +-t), (+-1, -s, 0), (0, s, +-1); edge 2), checked here exactly."""
from fractions import Fraction as Fr
import mpmath as mp
from field import Field

mp.mp.dps = 60


def F_sqrt2():
    return Field([('r2', 2, {(0,): 2}, mp.sqrt(2))])


def tetrahedron(F=None):
    F = F or F_sqrt2()
    c = F.const
    V = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
    return dict(name='tetrahedron', F=F, V=[tuple(c(x) for x in v) for v in V], elen=F.gen(0) * 2)


def triangular_bipyramid():
    F = F_sqrt2()
    c = F.const
    V = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1), (Fr(-5, 3),) * 3]
    return dict(name='triangular bipyramid (J12)', F=F, V=[tuple(c(x) for x in v) for v in V], elen=F.gen(0) * 2)


def octahedron(F=None):
    F = F or F_sqrt2()
    c = F.const
    V = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
    return dict(name='octahedron', F=F, V=[tuple(c(x) for x in v) for v in V], elen=F.gen(0))


def F_pent():
    r5 = mp.sqrt(5)
    return Field([('r5', 2, {(0, 0): 5}, r5), ('u', 2, {(0, 0): 10, (1, 0): 2}, mp.sqrt(10 + 2 * r5))])


def pentagonal_bipyramid():
    F = F_pent()
    c = F.const
    r5, u = F.gen(0), F.gen(1)
    c1 = (r5 - 1) * Fr(1, 4)
    s1 = u * Fr(1, 4)
    c2 = (r5 + 1) * Fr(-1, 4)
    s2 = u * (r5 - 1) * Fr(1, 8)
    h = (r5 - 1) * Fr(1, 2)
    z = c(0)
    V = [(c(1), z, z), (c1, s1, z), (c2, s2, z), (c2, -s2, z), (c1, -s1, z), (z, z, h), (z, z, -h)]
    return dict(name='pentagonal bipyramid (J13)', F=F, V=V, elen=u * (r5 - 1) * Fr(1, 4))


def snub_disphenoid():
    # (1 - q)/2 is a square in Q(q): sqrt((1 - q)/2) = q^2/2 + 9q/4 + 1/4 =: w (checked exactly below), so r s = w, t = 2w,
    # s = w r / q with 1/q = 2q^2 + 11q + 4, and all coordinates lie in Q(r), r^2 = q, of degree 6.
    q = mp.findroot(lambda x: 2 * x ** 3 + 11 * x ** 2 + 4 * x - 1, mp.mpf('0.169'))
    F = Field([('q', 3, {(0, 0): Fr(1, 2), (2, 0): Fr(-11, 2), (1, 0): -2}, q),
               ('r', 2, {(1, 0): 1}, mp.sqrt(q))])
    c = F.const
    Q, R = F.gen(0), F.gen(1)
    w = Q * Q * Fr(1, 2) + Q * Fr(9, 4) + Fr(1, 4)
    assert w * w * 2 == c(1) - Q and w.sign() > 0
    qinv = Q * Q * 2 + Q * 11 + 4
    assert Q * qinv == c(1)
    S = w * R * qinv
    assert S * S * Q * 2 == c(1) - Q and S.sign() > 0     # s^2 = (1 - q)/(2q)
    t = w * 2
    z, o = c(0), c(1)
    V = [(t, R, z), (-t, R, z), (z, -R, t), (z, -R, -t), (o, -S, z), (-o, -S, z), (z, S, o), (z, S, -o)]
    return dict(name='snub disphenoid (J84)', F=F, V=V, elen=c(2))


def F_23():
    return Field([('r2', 2, {(0, 0): 2}, mp.sqrt(2)), ('r3', 2, {(0, 0): 3}, mp.sqrt(3))])


def triaugmented_triangular_prism():
    F = F_23()
    c = F.const
    a, b = F.gen(0), F.gen(1)
    h = Fr(1, 2)
    z = c(0)
    V = []
    for zz in (h, -h):
        V += [(z, z, c(zz)), (c(1), z, c(zz)), (c(h), b * h, c(zz))]
    V += [(c(h), a * (-h), z),
          (c(Fr(3, 4)) + a * b * Fr(1, 4), b * Fr(1, 4) + a * Fr(1, 4), z),
          (c(Fr(1, 4)) - a * b * Fr(1, 4), b * Fr(1, 4) + a * Fr(1, 4), z)]
    return dict(name='triaugmented triangular prism (J51)', F=F, V=V, elen=c(1))


def gyroelongated_square_bipyramid():
    F = Field([('g', 4, {(0,): 2}, mp.mpf(2) ** mp.mpf('0.25'))])
    c = F.const
    g = F.gen(0)
    r2 = g * g
    h = g * g * g * Fr(1, 2)        # 2^(-1/4): height of the square antiprism of edge 1
    z = c(0)
    hf = Fr(1, 2)
    V = [(c(sx * hf), c(sy * hf), h * hf) for sx in (1, -1) for sy in (1, -1)]
    V += [(r2 * hf, z, h * (-hf)), (r2 * (-hf), z, h * (-hf)), (z, r2 * hf, h * (-hf)), (z, r2 * (-hf), h * (-hf))]
    top = h * hf + r2 * hf
    V += [(z, z, top), (z, z, -top)]
    return dict(name='gyroelongated square bipyramid (J17)', F=F, V=V, elen=c(1))


def F_5():
    return Field([('r5', 2, {(0,): 5}, mp.sqrt(5))])


def icosahedron(F=None):
    F = F or F_5()
    c = F.const
    ph = (F.gen(0) + 1) * Fr(1, 2)
    z = c(0)
    V = []
    for s1 in (1, -1):
        for s2 in (1, -1):
            V += [(z, c(s1), ph * s2), (c(s1), ph * s2, z), (ph * s2, z, c(s1))]
    return dict(name='icosahedron', F=F, V=V, elen=c(2))


# controls (not deltahedra)
def cube():
    F = F_sqrt2()
    c = F.const
    V = [(c(x), c(y), c(z)) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    return dict(name='cube (control)', F=F, V=V, elen=c(2))


def triangular_prism():
    F = F_23()
    c = F.const
    b = F.gen(1)
    h = Fr(1, 2)
    V = []
    for zz in (h, -h):
        V += [(c(0), c(0), c(zz)), (c(1), c(0), c(zz)), (c(h), b * h, c(zz))]
    return dict(name='triangular prism (control)', F=F, V=V, elen=c(1))


DELTAHEDRA = [tetrahedron, triangular_bipyramid, octahedron, pentagonal_bipyramid, snub_disphenoid,
              triaugmented_triangular_prism, gyroelongated_square_bipyramid, icosahedron]
