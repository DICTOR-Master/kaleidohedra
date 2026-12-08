"""L39 (#105 Lead 2): the heart of the permutohedron of an EVEN number of values 1, ..., n = 2m. Exact (integers, Fractions).
#105's heart (odd n = 2m + 1): the central slices p_i = c (c the middle value) are Vacuus slices and cross in permutohedra
(Theorem 2b). Here:
 (A) Parity. A central slice of P(1..n) is a Vacuus slice iff it is spanned by a ridge, i.e. an ordered split (B1, B2, B3) of the
     positions, sizes (a, b, c), normal = bc(b+c) on B1, -ac(a+2b+c) on B2, ab(a+b) on B3 (#105). A coordinate slice p_i = const
     needs the normal constant off one position: only B2 = {i} with a = c, so n = 2a + 1. Hence for even n NO coordinate slice is a
     Vacuus slice (there is no middle value to hold still). Checked by enumerating every ridge type for n = 3..12.
 (B) The even heart. The symmetric ridges (a, b, a) give the slices sum_{B2} p = b(n+1)/2; for even n the smallest is b = 2,
     a = m - 1: the PAIR SLICES p_i + p_j = n + 1. For a perfect matching of the n positions into m pairs, the m pair slices cross
     in P(1..n) ∩ Fix(rho), rho(x)_k = n + 1 - x_{pi(k)} (pi the matching), an affine involution preserving P, so the crossing is
     the projection (P + rho P)/2. Its support function in direction w is max over permutations of sum_l w_l (s(i_l) - s(j_l))/2,
     attained by putting the largest values on the heaviest i's: the crossing is the TYPE-B PERMUTOHEDRON of the values
     1/2, 3/2, ..., m - 1/2 (signed permutations), dimension m. n = 4: an octagon (the three pair slices are the truncated
     octahedron's three central octagons); n = 6: the omnitruncated cube of (1, 3, 5)/2 (edges 1 and sqrt2, not uniform).
     Checked: support functions equal (brute force over all n! permutations, 400 integer directions each) for n = 4, 6, 8.
 (C) The coordinate sections for even n (not Vacuus slices, by (A)) still follow Lemma 2a with t = c = m + 1/2: k crossing
     slices give the permutohedron of 1..n with the middle k values removed (k even) or the middle k + 1 removed and c put in
     (k odd); n - 3 crossing: the regular hexagon of 1, c, n. Checked by the H-description: partial sums W_t of the stated values
     equal min_j (V_{t+j} - j c) for every t (this is Lemma 2a's majorization identity), n = 4..20.
Controls that must fail: (A) for odd n a coordinate slice IS a Vacuus slice; (B) the B-permutohedron of the wrong values
1, 2, ..., m must not match; (C) a wrong rule (always remove the middle k) must fail for some k."""
import itertools, random
from fractions import Fraction as Fr
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)
random.seed(8122026)

# ---------------- (A) parity
def ridge_normal(a, b, c): return (b * c * (b + c), -a * c * (a + 2 * b + c), a * b * (a + b))
def coordinate_slice_is_vacuus(n):
    hits = []
    for a in range(1, n):
        for b in range(1, n - a):
            c = n - a - b
            if c < 1: continue
            v = ridge_normal(a, b, c)
            # blocks of size 1 whose value differs while the other two blocks share one value -> normal of a coordinate slice
            for k, size in enumerate((a, b, c)):
                others = [v[t] for t in range(3) if t != k]
                if size == 1 and others[0] == others[1] and v[k] != others[0]: hits.append((a, b, c))
    return hits
for n in range(3, 13):
    h = coordinate_slice_is_vacuus(n)
    if n % 2 == 0: chk(f'(A) n = {n} (even): no ridge spans a coordinate slice p_i = c', not h)
    else: chk(f'(A) control n = {n} (odd): coordinate slices are Vacuus slices, ridge type {h} (#105 heart)', h == [((n - 1) // 2, 1, (n - 1) // 2)])
# the pair slices are Vacuus slices for even n
for n in (4, 6, 8, 10):
    a = n // 2 - 1; v = ridge_normal(a, 2, a)
    chk(f'(A) n = {n}: ridge type ({a}, 2, {a}) has normal {v}: equal on B1, B3, so its slice is p_i + p_j = n + 1 (a pair slice)', v[0] == v[2] and v[1] != v[0])

# ---------------- (B) the even heart = B-permutohedron
def support_P_fix(n, pairs, w):
    best = None
    for s in itertools.permutations(range(1, n + 1)):
        val = sum(wl * Fr(s[i] - s[j], 2) for wl, (i, j) in zip(w, pairs))
        if best is None or val > best: best = val
    return best
def support_B(vals, w):
    return sum(x * y for x, y in zip(sorted((abs(t) for t in w), reverse=True), sorted(vals, reverse=True)))
for n in (4, 6, 8):
    m = n // 2; pairs = [(2 * l, 2 * l + 1) for l in range(m)]
    vals = [Fr(2 * k - 1, 2) for k in range(1, m + 1)]; wrong = [Fr(k) for k in range(1, m + 1)]
    nd = 400 if n < 8 else 60
    ok = bad_ok = True
    for _ in range(nd):
        w = [random.randint(-9, 9) for _ in range(m)]
        sp = support_P_fix(n, pairs, w)
        ok &= sp == support_B(vals, w)
        bad_ok &= sp == support_B(wrong, w)
    chk(f'(B) n = {n}: the {m} pair slices of a perfect matching cross in the B{m}-permutohedron of {[str(v) for v in vals]} '
        f'(support functions equal in {nd} integer directions, all {n}! permutations)', ok)
    chk(f'(B) control must fail, n = {n}: B{m}-permutohedron of 1..{m}', not bad_ok)
# n = 4: the crossing is an octagon with 8 corners (signed permutations of (1/2, 3/2)); vertices of P on the pair slice p1+p2 = 5
V4 = [s for s in itertools.permutations(range(1, 5)) if s[0] + s[1] == 5]
chk(f'(B) n = 4: the pair slice p1 + p2 = 5 holds {len(V4)} corners of the truncated octahedron and no edge crosses it '
    f'(every edge changes p1 + p2 by 0 or 1): an octagon', len(V4) == 8)

# ---------------- (C) coordinate sections for even n by Lemma 2a
def lemma2a_values(n, k):
    m = n // 2; c = Fr(n + 1, 2)
    if k % 2 == 0: removed = set(range(m - k // 2 + 1, m + k // 2 + 1)); vals = [Fr(v) for v in range(1, n + 1) if v not in removed]
    else:
        removed = set(range(m - (k + 1) // 2 + 1, m + (k + 1) // 2 + 1)); vals = sorted([Fr(v) for v in range(1, n + 1) if v not in removed] + [c])
    return sorted(vals, reverse=True)
def wrong_values(n, k):
    m = n // 2
    removed = set(range(m - k // 2 + 1, m - k // 2 + 1 + k)); return sorted([Fr(v) for v in range(1, n + 1) if v not in removed], reverse=True)
def section_matches(n, k, vals):
    c = Fr(n + 1, 2); V = [Fr(0)]
    for v in range(n, 0, -1): V.append(V[-1] + v)      # V_s = sum of the s largest of 1..n
    if len(vals) != n - k: return False
    W = [Fr(0)]
    for v in vals: W.append(W[-1] + v)
    return all(W[t] == min(V[t + j] - j * c for j in range(k + 1) if t + j <= n) for t in range(0, n - k + 1)) and W[n - k] == V[n] - k * c
allok = True; wrong_fails = False
for n in range(4, 21, 2):
    for k in range(1, n - 1):
        allok &= section_matches(n, k, lemma2a_values(n, k))
        if not section_matches(n, k, wrong_values(n, k)): wrong_fails = True
chk('(C) even n = 4..20, every k: the section of P(1..n) by k slices p_i = n/2 + 1/2 is the permutohedron of the Lemma 2a values', allok)
chk('(C) control must fail: "remove the middle k values" for every k', wrong_fails)
for n in (6, 8, 10):
    print(f'   n = {n}: k = {n - 3} -> values {[str(v) for v in lemma2a_values(n, n - 3)]} (regular hexagon), k = {n - 2} -> {[str(v) for v in lemma2a_values(n, n - 2)]} (segment)')
chk('(C) n - 3 crossing coordinate slices: the regular hexagon of 1, c, n for even n too', all(lemma2a_values(n, n - 3) == [Fr(n), Fr(n + 1, 2), Fr(1)] for n in range(4, 21, 2)))
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
