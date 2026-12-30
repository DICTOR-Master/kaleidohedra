# dod_angles_check_exact.py: exact rechecks of the numbers of the dodecahedron angles paper (integers and fractions only;
# no point of the build is constructed here, the terms come from two independent counts).
# Usage: dod_angles_check_exact.py TABLE.json RECOUNT.json
#   TABLE.json   = the exact table of whole shells 0..320 (study 2026-12-21-heptahedra-whole-shells, round 4: a, F, X, X_lin, parts)
#   RECOUNT.json = the independent recount of the terms (the study's original enumeration of all corners, run again)
# Each check prints ok/FAIL; controls must fail and print "control ... fails as it must".
import json, sys
from math import gcd, comb
from fractions import Fraction as Fr

table = json.load(open(sys.argv[1]))
recount = json.load(open(sys.argv[2]))['dodecahedron_whole']
NMAX = 320
bad = []
def ok(name, cond):
    print(('ok   ' if cond else 'FAIL ') + name)
    if not cond: bad.append(name)
def control(name, cond_that_must_be_false):
    print(('ok   control fails as it must: ' if not cond_that_must_be_false else 'FAIL control did not fail: ') + name)
    if cond_that_must_be_false: bad.append('control ' + name)

assert [r['n'] for r in table] == list(range(NMAX + 1))
a = [r['a'] for r in table]

# ---------- 1. the terms, two independent counts ----------
ok('terms 0..320: table = independent recount (%d terms in the recount)' % len(recount), a == recount[:NMAX + 1] and len(recount) >= NMAX + 1)
ok('every term divisible by 6', all(x % 6 == 0 for x in a))

# ---------- 2. F(n) and X(n) ----------
L = 3100
phi = list(range(L + 1))
for p in range(2, L + 1):
    if phi[p] == p:
        for k in range(p, L + 1, p): phi[k] -= phi[k] // p
def Psi(n): return sum(phi[m] for m in range(2, n + 2)) + sum(phi[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n):
    if n == 0: return 162
    return 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (1 if n % 3 == 0 else 0)
Fl = [F(n) for n in range(NMAX + 1)]
X = [Fl[n] - a[n] for n in range(NMAX + 1)]
ok('F(n) of the table = closed form, 0..320', all(table[n]['F'] == Fl[n] for n in range(NMAX + 1)))
ok('X(n) = F(n) - a(n) = X of the table, 0..320', all(table[n]['X'] == X[n] for n in range(NMAX + 1)))
ok('X(0) = 0 and X(n) > 0 for 1 <= n <= 320', X[0] == 0 and all(X[n] > 0 for n in range(1, NMAX + 1)))
ok('X(n) divisible by 12, 0..320', all(x % 12 == 0 for x in X))
def cmin(lo):
    c = 0
    while any(X[n] ** 2 > c * c * n ** 3 for n in range(lo, NMAX + 1)): c += 1
    return c
print('     smallest c with X(n)^2 <= c^2 n^3 on n..320 from n = 1, 10, 100:', cmin(1), cmin(10), cmin(100))
ok('X(n)^2 <= 1296 n^3 on 1..320', all(X[n] ** 2 <= 1296 * n ** 3 for n in range(1, NMAX + 1)))
ok('X(n) <= 66 n on 1..320', all(X[n] <= 66 * n for n in range(1, NMAX + 1)))
print('     a(320), F(320), X(320):', a[320], Fl[320], X[320])
print('     X(n), n = 0..40:', X[:41])
print('     sum X(1..320) =', sum(X[1:]), '; sum X_lin(1..320) =', sum(table[n]['X_lin'] for n in range(1, NMAX + 1)))
control('a(n) = F(n) at every shell 1..320 (mismatches %d)' % sum(1 for n in range(1, NMAX + 1) if a[n] != Fl[n]),
        all(a[n] == Fl[n] for n in range(1, NMAX + 1)))
control('F with Psi(n) replaced by its first sum (odd m from n+2 to 2n+3 left out) is still an upper bound, 1..320',
        all(Fl[n] - 12 * sum(phi[m] for m in range(n + 2, 2 * n + 4) if m % 2) - a[n] >= 0 for n in range(1, NMAX + 1)))

# ---------- 3. the pieces of F, for every n up to 2000 (polynomial identities checked exactly) ----------
def i3(n): return comb(n - 1, 2) + comb(n, 2) + comb(n + 1, 2) + 3 * comb(n + 1, 2) + 3 * comb(n, 2)
def i2(n): return 6 * n + 1 - 2 * (1 if n % 3 == 0 else 0)
def b(n): return (5 * n - 1) // 2
ok('i3(n) = C(n-1,2) + 4C(n,2) + 4C(n+1,2) = (9n^2 - 3n + 2)/2, 1..2000',
   all(i3(n) == comb(n - 1, 2) + 4 * comb(n, 2) + 4 * comb(n + 1, 2) and 2 * i3(n) == 9 * n * n - 3 * n + 2 for n in range(1, 2001)))
ok('Rn = 48 i3 + 66 i2 + 18 = 216n^2 + 324n + 132 - 132[3|n], 1..2000',
   all(48 * i3(n) + 66 * i2(n) + 18 == 216 * n * n + 324 * n + 132 - 132 * (n % 3 == 0) for n in range(1, 2001)))
ok('M(n) = 3(2 i2 + 4 b + 4) = 66n + 9 - 3(-1)^n - 12[3|n], 1..2000',
   all(3 * (2 * i2(n) + 4 * b(n) + 4) == 66 * n + 9 - 3 * (-1) ** n - 12 * (n % 3 == 0) for n in range(1, 2001)))
ok('F = 12 Psi + 6 + Rn - M, 1..2000 (polynomial part)',
   all(6 + 216 * n * n + 324 * n + 132 - 132 * (n % 3 == 0) - (66 * n + 9 - 3 * (-1) ** n - 12 * (n % 3 == 0))
       == 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0) for n in range(1, 2001)))

# ---------- 4. the corner triples and the presence rule, from the pieces' corner offsets ----------
def triples(n):  # corners of whole shell n in one cone, frame coordinates: 2(a,b,c) + o and 2(a,b,c) + (2,2,2) - o
    offs = [(0, 0, 0)]
    for x in range(3):
        e = [0, 0, 0]; e[x] = 2; offs.append(tuple(e))
        for k in range(3):
            if k != x:
                f = [0, 0, 0]; f[x] = 2; f[k] = 1; offs.append(tuple(f))
    S = set()
    for m, turned in ((n, False), (n - 1, True)):
        if m < 0: continue
        for A_ in range(m + 1):
            for B_ in range(m + 1 - A_):
                C_ = m - A_ - B_
                for o in offs:
                    if turned: S.add((2 * A_ + 2 - o[0], 2 * B_ + 2 - o[1], 2 * C_ + 2 - o[2]))
                    else: S.add((2 * A_ + o[0], 2 * B_ + o[1], 2 * C_ + o[2]))
    return S
def families(n):
    S = set()
    for s in range(2 * n, 2 * n + 5):
        for x in range(s + 1):
            for y in range(s + 1 - x):
                t = (x, y, s - x - y); odd = sum(v % 2 for v in t)
                if odd == 0 and (s in (2 * n, 2 * n + 2) or (s == 2 * n + 4 and min(t) >= 2)): S.add(t)
                if odd == 1:
                    ev = [v for v in t if v % 2 == 0]
                    if s == 2 * n + 3 and max(ev) >= 2: S.add(t)
                    if s == 2 * n + 1 and max(ev) >= 2: S.add(t)
    return S
ok('Proposition 1: corner triples of whole shell n = the five families (E0, E1, E2, O3, O1), n = 1..14',
   all(triples(n) == families(n) for n in range(1, 15)))
def kind(t):
    allpos = min(t) > 0
    odd = [v for v in t if v % 2]; ev = [v for v in t if v % 2 == 0]
    return allpos, (len(odd) == 1 and max(ev) > 0)
def present(s, allpos, oddk, n, drop_n2=False):
    return (n % s == 0 or (n + 1) % s == 0 or (allpos and not drop_n2 and (n + 2) % s == 0)
            or (oddk and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0)))
def prim_upto(S):
    out = []
    for s in range(1, S + 1):
        for x in range(s + 1):
            for y in range(s + 1 - x):
                z = s - x - y
                if gcd(gcd(x, y), z) == 1: out.append((x, y, z))
    return out
P12 = prim_upto(2 * 12 + 4)
diff = 0; diff_ctl = 0
for n in range(1, 13):
    T = triples(n)
    for t in P12:
        s = sum(t)
        if s > 2 * n + 4: continue
        has = any(tuple(k * v for v in t) in T for k in range(1, (2 * n + 4) // s + 1))
        ap, ok_ = kind(t)
        diff += has != present(s, ap, ok_, n)
        diff_ctl += has != present(s, ap, ok_, n, drop_n2=True)
ok('Proposition 2 (presence rule) = "has a multiple among the corners", every primitive triple of level <= 2n+4, n = 1..12', diff == 0)
control('presence rule without the n + 2 clause (%d differences)' % diff_ctl, diff_ctl == 0)
# axis cone: reduced pairs (beta, gamma) of the corners of whole shell n number Psi(n) (+ the two boundary pairs)
def axis_pairs(n):
    P = set()
    for t in triples(n):
        p, q = t[1], t[2]
        if p == 0 and q == 0: continue
        g = gcd(p, q); P.add((p // g, q // g))
    return P
ok('Lemma (axis cones): reduced pairs (p, q), p, q >= 1, of whole shell n number Psi(n), plus (1,0), (0,1); n = 1..14',
   all(len(axis_pairs(n) - {(1, 0), (0, 1)}) == Psi(n) and {(1, 0), (0, 1)} <= axis_pairs(n) for n in range(1, 15)))
# wall rays and mirror-segment rays by the presence rule
def wall_count(n): return sum(1 for m in range(2, 2 * n + 4) for p in range(1, m) if gcd(p, m) == 1
                              and present(m, False, (p % 2) != ((m - p) % 2), n))
def seg_count(n): return sum(1 for s in range(3, 2 * n + 5) for q in range(1, (s + 1) // 2) if gcd(q, s) == 1 and s - 2 * q >= 1
                             and present(s, True, (s - 2 * q) % 2 == 1 and q % 2 == 0, n))
ok('open wall: reduced pairs present = i2(n) = 6n + 1 - 2[3|n], n = 1..200', all(wall_count(n) == i2(n) for n in range(1, 201)))
ok('mirror segment (p, q, q): rays present = b(n) = floor((5n - 1)/2), n = 1..200', all(seg_count(n) == b(n) for n in range(1, 201)))
control('wall count with 2n + 3 left out of the presence rule equals i2(n), n = 1..50',
        all(sum(1 for m in range(2, 2 * n + 4) for p in range(1, m) if gcd(p, m) == 1 and
                (n % m == 0 or (n + 1) % m == 0 or ((p % 2) != ((m - p) % 2) and (2 * n + 1) % m == 0))) == i2(n) for n in range(1, 51)))

# ---------- 5. the limit: the constants, exactly ----------
# 216 = 48 * 9/2 (the five corner layers of a middle cone have (9n^2 - 3n + 2)/2 interior rays); Psi(n) ~ 9n^2/pi^2 because
# sum_{m <= x} phi(m) ~ (3/pi^2) x^2 and sum_{m <= x, m odd} phi(m) ~ (x^2/4) * prod_{p odd} (1 - p^-2) = (x^2/4)(6/pi^2)(4/3) = (2/pi^2) x^2:
c_all = Fr(3); c_odd = Fr(1, 4) * Fr(6) * Fr(4, 3)          # coefficients of x^2/pi^2
c_Psi = c_all * 1 + c_odd * (Fr(2) ** 2 - 1)                 # Psi(n) = Phi(n+1) + [odd sums from n+2 to 2n+3]
ok('constants: 48 * 9/2 = 216, odd-totient density 2/pi^2, Psi ~ 9 n^2/pi^2, 12 * 9 = 108',
   48 * Fr(9, 2) == 216 and c_odd == 2 and c_Psi == 9 and 12 * c_Psi == 108)
print('     exact values of Psi(n): ' +
      ', '.join('n = %d: Psi = %d' % (n, Psi(n)) for n in (10, 100, 300)))

# ---------- 6. the golden maps A to E (X_lin), map only, shells 1..100 ----------
NL = 100
SMAX = 2 * NL + 3
def red(t):
    g = gcd(gcd(abs(t[0]), abs(t[1])), abs(t[2])); return tuple(v // g for v in t)
maps = {
 'A': (lambda t: t[0] > 0 and t[1] > t[2] > 0, lambda t: (3 * t[0] + 10 * t[2], 3 * t[1] - 3 * t[2], 3 * t[1] - 2 * t[2])),
 'B': (lambda t: t[0] > 0 and t[1] > t[2] > 0, lambda t: (4 * t[0] + 10 * t[2], t[0] + 3 * t[1] - 2 * t[2], 3 * t[1] - 3 * t[2])),
 'C': (lambda t: t[0] > 0 and t[1] == 0 and t[2] > 0, lambda t: (t[0], t[2], t[2])),
 'D': (lambda t: t[0] == 0 and t[1] > t[2] > 0, lambda t: (10 * t[2], 3 * t[1] - 3 * t[2], 3 * t[1] - 2 * t[2])),
 'E': (lambda t: t[0] > 0 and t[1] == 0 and t[2] > 0, lambda t: (4 * t[0], t[0] + 3 * t[2], 3 * t[2])),
}
groups = {k: {} for k in maps}
for t in prim_upto(SMAX):
    for k, (src, mp) in maps.items():
        if not src(t): continue
        u = red(mp(t)); key = (sum(t),) + kind(t) + (sum(u),) + kind(u)
        groups[k][key] = groups[k].get(key, 0) + 1
def letter(k, n):
    return sum(c for (s, ap, od, s2, ap2, od2), c in groups[k].items() if present(s, ap, od, n) and present(s2, ap2, od2, n))
xl_ok = True; parts_ok = True
for n in range(1, NL + 1):
    v = {k: letter(k, n) for k in maps}
    if 12 * (1 + sum(v.values())) != table[n]['X_lin']: xl_ok = False
    if table[n].get('parts') and any(table[n]['parts'][k] != v[k] for k in maps): parts_ok = False
ok('X_lin(n) = 12(1 + A + B + C + D + E)(n) by the five integer maps = X_lin of the table, n = 1..100', xl_ok)
ok('each letter A..E = the table, n = 1..100', parts_ok)
print('     A, B, C, D, E at n = 1..12:', [[letter(k, n) for n in range(1, 13)] for k in maps])
control('map E with 3c replaced by 2c gives the table X_lin, n = 1..20',
        all(12 * (1 + sum(letter(k, n) for k in 'ABCD') + sum(1 for t in prim_upto(2 * n + 3) if maps['E'][0](t)
            and present(sum(t), *kind(t), n) and present(sum(red((4 * t[0], t[0] + 2 * t[2], 2 * t[2]))), *kind(red((4 * t[0], t[0] + 2 * t[2], 2 * t[2]))), n)))
            == table[n]['X_lin'] for n in range(1, 21)))

# ---------- 7. the plane family L(n) (Theorem 11.1): closed form = count by definition, 1..320 ----------
def cprime(M): return sum(1 for bb in range(1, (M + 1) // 2) if 2 * bb < M and gcd(bb, M) == 1 and bb % 3)
def Lclosed(n):
    tot = Fr(0)
    for N in (n, n + 1, n + 2):
        if N % 2 == 0 and N >= 6:
            tot += Fr(N // 2 - 1 - (N % 4 == 0), 2) - (N % 4 == 0) * cprime(N // 2)
    return tot
def Ldef(n):
    cnt = 0
    for d in range(3, (n + 2) // 2 + 1):
        if not any(N % (2 * d) == 0 for N in (n, n + 1, n + 2)): continue
        for bb in range(1, d):
            aa = d - 2 * bb
            if aa < 1 or gcd(aa, bb) != 1: continue
            m = 3 * d // gcd(3, bb)
            if m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3): cnt += 1
    return cnt
ok('L(n) closed form = count by definition, n = 1..320', all(Lclosed(n) == Ldef(n) for n in range(1, NMAX + 1)))
print('     L(1..30):', [Ldef(n) for n in range(1, 31)])
control("L(n) closed form without the c' term equals the count, n = 1..320",
        all(sum(Fr(N // 2 - 1 - (N % 4 == 0), 2) for N in (n, n + 1, n + 2) if N % 2 == 0 and N >= 6) == Ldef(n) for n in range(1, NMAX + 1)))

# ---------- 8. the fixed rays: 12 + w(n) ----------
def w5(n): return 12 * (n * (n + 1) % 4 == 0) * (n >= 5)
def w7(n): return 12 * (n * (n + 1) % 4 == 0) * (n >= 7)
ok('12[4 | n(n+1)][n >= 5] = 12[4 | n(n+1)][n >= 7] for n >= 1 (the two forms of w), and period 4 from n = 7', all(w5(n) == w7(n) for n in range(1, 401)))

# ---------- 9. family T (Theorem 14.3): content and level ----------
okT = True
for aa in range(1, 151):
    for bb in range(1, 151):
        if gcd(aa, bb) != 1: continue
        t2 = (aa * (aa + bb), aa * bb, 2 * bb * (aa + 2 * bb))
        g = gcd(gcd(t2[0], t2[1]), t2[2])
        if g != gcd(aa, 4) or sum(t2) != (aa + 2 * bb) ** 2: okT = False
ok('family T: content of (a(a+b), ab, 2b(a+2b)) = gcd(a, 4) and level (a+2b)^2/content, coprime a, b <= 150', okT)

# ---------- 10. the construction in the proof of Theorem 1 (map A, survivors) ----------
def construction(S, S2):
    R = S2 - 3 * S
    found = []
    for c in range(1, R // 5 + 1):
        if (c - 2 * R) % 3: continue
        if 5 * c >= R: continue
        if (R - 2 * c) % 3: continue
        bb = (R - 2 * c) // 3; aa = S - bb - c
        if aa < 1 or not bb > c: continue
        t = (aa, bb, c); u = (3 * aa + 10 * c, 3 * bb - 3 * c, 3 * bb - 2 * c)
        gu = gcd(gcd(u[0], u[1]), u[2])
        if gcd(gcd(aa, bb), c) != 1 or gu != 1 or sum(u) != S2: return None
        found.append(t)
    return found
res = [(S, S2, len(construction(S, S2) or []), Fr(S, 40) - 2) for S, S2 in ((101, 403), (200, 901), (997, 4001), (1000, 5501), (503, 1763), (64, 347))]
print('     (S, S\', triples of the construction, S/40 - 2):', [(r[0], r[1], r[2], str(r[3])) for r in res])
ok('construction: every triple primitive, content of A t equal to 1, partner level S\'; at least S/40 - 2 triples',
   all(construction(S, S2) is not None and r >= bnd for S, S2, r, bnd in res))

# ---------- 11. Lemma 17.1 instance: q(m) = phi_{1/4}(m) differs from phi(m)/4 by at most 2^omega(m) ----------
def omega(m):
    k = 0; p = 2
    while p * p <= m:
        if m % p == 0:
            k += 1
            while m % p == 0: m //= p
        p += 1
    return k + (m > 1)
ok('|q(m) - phi(m)/4| <= 2^omega(m), q(m) = #{1 <= r <= m/4 : gcd(r, m) = 1}, m = 1..3000',
   all(abs(Fr(sum(1 for r in range(1, m // 4 + 1) if gcd(r, m) == 1)) - Fr(phi[m], 4)) <= 2 ** omega(m) for m in range(1, 3001)))

print('FINAL ' + ('ok' if not bad else 'FAIL ' + '; '.join(bad)))
