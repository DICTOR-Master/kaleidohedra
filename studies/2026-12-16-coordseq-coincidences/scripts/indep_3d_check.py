"""Rule paper, bullet-proof item (1) (DICTO 18 Dec 2026, "I want the paper bullet proof"). Purpose: check Theorem 1 (the Hägg sum
rule) and its Corollary against coordination sequences computed WITHOUT the layer model of the proof: the atoms of each stacking are
built as points of space with exact integer coordinates, the bonds are found from distances alone, and the shells are counted by a
plain breadth-first search over those bonds. Shares no code with coinc.py or split_formula_check.py.

Geometry (in-plane lattice constant 1, ideal tetrahedra, bond length b, b^2 = 3/8): a site of bilayer k at in-plane position
i a1 + j a2 + p (a1 + a2)/3, p = 0, 1, 2 for the letter A, B, C; lower atom at height 4k (units b/3), upper atom at 4k + 3.
Coordinates (u, v, z) = (3i + p, 3j + p, height); 72 x squared distance = 8 (du^2 + du dv + dv^2) + 3 dz^2, an integer.
Bonds = the pairs at the least squared distance found over all candidate pairs (not assumed); every atom must have exactly 4.

Prediction from the theorem as the paper states it: atomic layers t (bilayer k: 2k lower, 2k + 1 upper); the slanted crossing
between 2k + 1 and 2k + 2 has Hägg sign + if the letters go on cyclically (A->B->C), - otherwise; between layers t0 and t, s = number
of slanted crossings, sigma = |sum of their signs| (the Hägg sum); count = T_{s+1} + (s^2 - sigma^2)/4 at n = d, 3(s + 2m) at
n = d + 2m (m >= 1), 0 otherwise; layer t0: 1 at n = 0, 3n at even n >= 2. Corollary: S(n) = D(n) + the two products.
EXACT (integers). With Claude (Anthropic). Usage: indep_3d_check.py PMAX N"""
import itertools, sys
PMAX, N = int(sys.argv[1]), int(sys.argv[2])
def canon(s):
    best = None
    for t in (s, s[::-1]):
        for r in range(len(t)):
            u = t[r:] + t[:r]; m = {}
            for c in u:
                if c not in m: m[c] = 'ABC'[len(m)]
            w = ''.join(m[c] for c in u); best = w if best is None or w < best else best
    return best
stacks = set()
for p in range(2, PMAX + 1):
    for s in itertools.product('ABC', repeat=p):
        if s[0] == 'A' and all(s[i] != s[(i + 1) % p] for i in range(p)):
            t = canon(''.join(s))
            if all(len(t) % q or t != t[:q] * (len(t) // q) for q in range(1, len(t))): stacks.add(t)
stacks = sorted(stacks, key=lambda t: (len(t), t))
def d2(a, b):
    du, dv, dz = a[0] - b[0], a[1] - b[1], a[2] - b[2]; return 8 * (du * du + du * dv + dv * dv) + 3 * dz * dz
def make(stack):
    P = len(stack); L = ['ABC'.index(c) for c in stack]
    def is_atom(q):   # q = (u, v, z): an atom of the stacking?
        u, v, z = q; k, r = divmod(z, 4)
        if r not in (0, 3): return False
        p = L[k % P]; return (u - p) % 3 == 0 and (v - p) % 3 == 0
    # candidate offsets: all (du, dv, dz) with |du|, |dv| <= 4, |dz| <= 8
    offs = [(a, b, c) for a in range(-4, 5) for b in range(-4, 5) for c in range(-8, 9) if (a, b, c) != (0, 0, 0)]
    return is_atom, offs
bad_deg = 0; bondlens = set(); gaps = set()
def nbr_fn(stack):
    is_atom, offs = make(stack); cache = {}
    def nbrs(q):
        if q in cache: return cache[q]
        c = [(d2((0, 0, 0), o), o) for o in offs if is_atom((q[0] + o[0], q[1] + o[1], q[2] + o[2]))]
        m = min(x for x, _ in c); r = [(q[0] + o[0], q[1] + o[1], q[2] + o[2]) for x, o in c if x == m]
        global bad_deg; bondlens.add(m); gaps.add(min(x for x, _ in c if x > m))
        if len(r) != 4: bad_deg += 1
        cache[q] = r; return r
    return nbrs
def bfs(stack, q0):
    nb = nbr_fn(stack); seen = {q0}; front = [q0]; out = [1]
    for _ in range(N):
        nxt = set()
        for q in front:
            for w in nb(q):
                if w not in seen: nxt.add(w)
        seen |= nxt; front = list(nxt); out.append(len(nxt))
    return out
T = lambda r: r * (r + 1) // 2
def predict(stack, k0, up, control=False):
    P = len(stack); L = ['ABC'.index(c) for c in stack]
    sign = lambda k: 1 if (L[(k + 1) % P] - L[k % P]) % 3 == 1 else -1   # crossing between layers 2k + 1 and 2k + 2
    t0 = 2 * k0 + up; out = []
    for n in range(N + 1):
        tot = 0
        for t in range(t0 - n, t0 + n + 1):
            d = abs(t - t0)
            if (n - d) % 2: continue
            if t == t0: tot += 1 if n == 0 else 3 * n; continue
            lo, hi = min(t, t0), max(t, t0)
            sg = [sign(k) for k in range((lo - 1) // 2, hi // 2) if lo <= 2 * k + 1 and 2 * k + 2 <= hi]
            s, sig = len(sg), (len(sg) if control else abs(sum(sg))); m = (n - d) // 2
            tot += T(s + 1) + (s * s - sig * sig) // 4 if m == 0 else 3 * (s + 2 * m)
        out.append(tot)
    return out
kinds = mism = ctrl_hit = ctrl_n = 0
D = bfs('ABC', (0, 0, 0))
print(f'cubic diamond from coordinates: {D[:8]} (A008253: 1, 4, 12, 24, 42, 64, 92, 124)', flush=True)
print(f'lonsdaleite from coordinates: {bfs("AB", (0, 0, 0))[:8]}', flush=True)
for i, s in enumerate(stacks):
    for k in range(len(s)):
        p = 'ABC'.index(s[k])
        for up in (0, 1):
            q0 = (p, p, 4 * k + 3 * up); got = bfs(s, q0); pr = predict(s, k, up); kinds += 1
            if set(s[j] for j in range(len(s))) != set('ABC') or s != 'ABC':
                ctrl_n += 1; ctrl_hit += got != predict(s, k, up, control=True)
            if got != pr:
                mism += 1
                if mism <= 5: print('MISMATCH', s, k, up, got[:10], pr[:10], flush=True)
    print(f'PROGRESS {(i + 1) / len(stacks):.3f} {s}', flush=True)
print(f'{len(stacks)} stackings of period <= {PMAX}, {kinds} atoms (every atom position of one period, lower and upper), n <= {N}')
print(f'bond squared length (x72) found: {sorted(bondlens)}; next distance: {sorted(gaps)}; atoms without exactly 4 bonds: {bad_deg}')
print(f'mismatches between the 3D breadth-first counts and the Hägg sum rule: {mism}')
print(f'control (every Hägg sum replaced by s, the cubic-diamond value): differs from the 3D counts for {ctrl_hit} of {ctrl_n} non-cubic atoms')
print('FINAL ok' if ctrl_hit == ctrl_n and mism == 0 and bad_deg == 0 and bondlens == {27} and D[:8] == [1, 4, 12, 24, 42, 64, 92, 124] else 'FINAL FAIL')
