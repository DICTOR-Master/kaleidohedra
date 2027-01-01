# Check for XBOUND.md, step C1:
# For every ordered pair (j, i) of middle cones, the three quadratic forms Q_1, Q_2, Q_3 of the partner map
# (the entries of the partner triple; forms.json of the Theorem 4(a) second program).
# Question 1: do the three forms have a common zero on the plane t1 + t2 + t3 = 0 (over the algebraic closure)?
#   If not, then for every prime p of good reduction the common zeros mod p avoid the plane sum = 0,
#   so each of the at most four lines of common zeros mod p meets a level plane {sum = s mod p} in one point.
# Question 2: is the sum q = Q_1 + Q_2 + Q_3 identically zero on the plane sum = 0?  (a weaker sanity check)
# Usage: geom python3 -I chk_sigma.py FORMS.json
import sys, json
from fractions import Fraction as Fr

def lincomb_mul(u, v):
    """(u0 x + u1 y) * (v0 x + v1 y) -> [x^2, x y, y^2] coefficients."""
    return [u[0]*v[0], u[0]*v[1] + u[1]*v[0], u[1]*v[1]]

def restrict(G):
    """Q(t) = t^T G t with t = (x, y, -x-y); returns [a, b, c] with Q = a x^2 + b x y + c y^2."""
    L = [(Fr(1), Fr(0)), (Fr(0), Fr(1)), (Fr(-1), Fr(-1))]
    out = [Fr(0), Fr(0), Fr(0)]
    for a in range(3):
        for b in range(3):
            g = G[a][b]
            if g == 0:
                continue
            m = lincomb_mul(L[a], L[b])
            for k in range(3):
                out[k] += g * m[k]
    return out

def polygcd(p, q):
    """gcd of two dense polynomial coefficient lists (low degree first) over Q; [] means the zero polynomial."""
    def trim(a):
        while a and a[-1] == 0:
            a.pop()
        return a
    p, q = trim(list(p)), trim(list(q))
    while q:
        # p mod q
        while len(p) >= len(q):
            f = p[-1] / q[-1]
            sh = len(p) - len(q)
            for k in range(len(q)):
                p[sh + k] -= f * q[k]
            trim(p)
            if not p:
                break
        p, q = q, p
    return p

forms = json.load(open(sys.argv[1]))
bad_sigma, bad_inf, zero_q, nfull = [], [], [], 0
for rec in forms:
    G = [[[Fr(rec['G'][k][a][b]) for b in range(3)] for a in range(3)] for k in range(3)]
    R = [restrict(G[k]) for k in range(3)]          # [a, b, c]: a x^2 + b x y + c y^2
    polys = [[r[2], r[1], r[0]] for r in R]          # low degree first in x, with y = 1
    if all(all(c == 0 for c in r) for r in R):
        zero_q.append((rec['j'], rec['i']))
        continue
    g = polys[0]
    for k in (1, 2):
        g = polygcd(g, polys[k])
    deg = len(g) - 1 if g else 99
    if deg >= 1:
        bad_sigma.append((rec['j'], rec['i'], rec['tj'], rec['ti'], deg))
    if all(r[0] == 0 for r in R):                    # the point (x : y) = (1 : 0) at infinity of this chart
        bad_inf.append((rec['j'], rec['i'], rec['tj'], rec['ti']))
    qs = [R[0][k] + R[1][k] + R[2][k] for k in range(3)]
    if all(c == 0 for c in qs):
        nfull += 1

print('pairs read:', len(forms))
print('all three forms vanish identically on sum = 0:', len(zero_q), zero_q[:5])
print('common zero on sum = 0 (finite part):', len(bad_sigma), bad_sigma[:10])
print('common zero at the point (1 : -1 : 0):', len(bad_inf), bad_inf[:10])
print('q = Q1+Q2+Q3 identically zero on sum = 0:', nfull)

# Intersection with the 156 non-empty windows of Theorem 4(a).
try:
    dec = json.load(open('decision.json'))
    ne = {(r['j'], r['i']) for r in dec if r['nonempty']}
    print('non-empty windows:', len(ne))
    bs = {(r[0], r[1]) for r in bad_sigma}
    bi = {(r[0], r[1]) for r in bad_inf}
    print('non-empty AND common zero on sum = 0:', len(ne & bs), sorted(ne & bs)[:20])
    print('non-empty AND common zero at (1:-1:0):', len(ne & bi), sorted(ne & bi)[:20])
    types = {}
    for r in forms:
        types[(r['j'], r['i'])] = (r['tj'], r['ti'])
    print('types of those:', sorted({types[p] for p in (ne & (bs | bi))}))
except FileNotFoundError:
    print('no decision.json')

LIN = {(2,8),(8,2),(9,3),(3,9),(5,3),(3,5),(6,8),(8,6)}
lin_ne = {p for p in ne if types[p] in LIN}
quad_ne = ne - lin_ne
print('linear non-empty:', len(lin_ne), ' quadratic non-empty:', len(quad_ne))
print('quadratic non-empty that are bad:', len(quad_ne & (bs | bi)), sorted((quad_ne & (bs|bi))))
print('linear non-empty that are bad:', len(lin_ne & (bs | bi)))

badq = quad_ne & (bs | bi)
rev = {(i, j) for (j, i) in badq}
print('reverses of the 12 bad quadratic pairs: all non-empty windows?', rev <= ne)
print('reverses that are themselves bad:', len(rev & (bs | bi)), sorted(rev & (bs | bi)))
print('types of the 12 bad quadratic pairs:', sorted(types[p] for p in badq))
