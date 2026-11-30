# How much the symmetries cut the length-20 data (1 Dec 2026, DICTO "yes go ahead with all three", item 2; with Claude (Anthropic)).
# The point group about the start atom's column: rotations (x, y) -> (-x - y, x) (120 degrees, basis a1, a2 at 60 degrees) and the
# mirror (x, y) -> (y, x), six maps D3. Each must keep the position class (x = y = s mod 3) and the bond vectors SV: checked first.
# Then: D3-orbits of the arc-table paths and of the candidate meeting pairs (as unordered four-point classes before nrm), per
# letter pattern, at l = 20 (far lengths 6, 8, 10; arcs 2..8); and letter negation b -> -b pairs the patterns.
import sys, time
src = open('law18_terms.py').read(); src = src[:src.index("LAW = {")]
exec(compile(src, "law18_terms", "exec"))
R = lambda p: (-p[0] - p[1], p[0]); M = lambda p: (p[1], p[0])
G = [lambda p: p, R, lambda p: R(R(p)), M, lambda p: M(R(p)), lambda p: M(R(R(p)))]
ok = all(sorted(g(v) for v in SV) == sorted(SV) for g in G) and all((g((s + 3 * a, s + 3 * b))[0] - s) % 3 == 0 and (g((s + 3 * a, s + 3 * b))[1] - s) % 3 == 0 for g in G for s in range(3) for a in range(-2, 3) for b in range(-2, 3))
print("D3 keeps the bond vectors and every position class:", ok, flush=True)
ga = lambda g, a: (a[0],) + g((a[1], a[2])) + (a[3],)
canon = lambda path: min(tuple(ga(g, a) for a in path) for g in G)
OFF = 20; PATS = [(1, 0), (1, 2), (2, 0), (2, 1)]; tot = {}
for b1, b2 in PATS[:2]:                      # (2,0), (2,1) are the letter negations of these: same counts (checked in data20_size)
    sig = lambda j, b1=b1, b2=b2: {1: b1, 2: b2}.get(j, 0)
    ext, _ = make(sig); t0 = time.time()
    tp = sum(len(ext(i, ((0, 0, 0, 1),))) for i in (2, 4, 6, 8)); to = sum(len({canon(l) for l in ext(i, ((0, 0, 0, 1),))}) for i in (2, 4, 6, 8))
    mp = 0; mo = set(); offs = range(-OFF, OFF + 1)
    for n in (6, 8, 10):
        for i in range(2, n, 2):
            L1 = [l for l in ext(i, ((0, 0, 0, 1),)) if l[0][0] == 0 and l[0][3] == 1]
            for f in [(dx, dy) for dx in offs for dy in offs if dx % 3 == 0 and dy % 3 == 0]:
                L2 = [l for l in ext(n - i, ((0, f[0], f[1], 1),)) if l[0][0] == 0 and l[0][3] == 1]
                for l1 in L1:
                    s1 = set(l1)
                    for l2 in L2:
                        if s1 & set(l2):
                            mp += 1; mo.add((n, i, min((tuple(ga(g, a) for a in l1), tuple(ga(g, a) for a in l2)) for g in G)))
    tot[(b1, b2)] = (tp, to, mp, len(mo))
    print(f"far {b1}{b2}: table paths {tp} -> {to} orbits (x{tp / to:.2f}); meeting pairs {mp} -> {len(mo)} orbits (x{mp / len(mo):.2f}) ({time.time() - t0:.0f} s)", flush=True)
T = sum(v[0] for v in tot.values()) * 2; To = sum(v[1] for v in tot.values()); C = sum(v[2] for v in tot.values()) * 2; Co = sum(v[3] for v in tot.values())
print(f"all four patterns: table paths {T} -> {To} (x{T / To:.1f} with letter negation), meeting pairs {C} -> {Co} (x{C / Co:.1f})")
print("FINAL ok" if ok else "FINAL FAIL (D3 is not a symmetry here)")
