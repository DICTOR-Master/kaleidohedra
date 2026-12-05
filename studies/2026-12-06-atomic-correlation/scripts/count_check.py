"""Compare the heptahedra counts with the Mackay icosahedron counts (exact integers).

Mackay shell n (n >= 1): 10 n^2 + 2 sites (OEIS A005901); cumulative 1, 13, 55, 147, ...
Heptahedra: dodecahedron shells 60 T(n), Penta-die shells 360 T(n), T(n) = n(n+1)/2;
dodecahedron filled skins 60 m^2, icosahedron filled skins 20 m^2 (#126, Theorem 8).
Prints the number of coincidences for n, m < N, per-shell and cumulative, both ways.
Also checks Euler for the class-(n,0) geodesic triangulation: V = 10n^2+2, E = 30n^2, F = 20n^2.
Ends with FINAL ok.
"""
N = 2000
T = lambda n: n * (n + 1) // 2
mack_shell = {10 * n * n + 2 for n in range(1, N)}
mack_cum, s = set(), 1
for n in range(1, N):
    s += 10 * n * n + 2
    mack_cum.add(s)
seqs = {
    "dodecahedron shells 60T(n)": [60 * T(n) for n in range(1, N)],
    "Penta-die shells 360T(n)": [360 * T(n) for n in range(1, N)],
    "dodecahedron filled skins 60m^2": [60 * m * m for m in range(1, N)],
    "icosahedron filled skins 20m^2": [20 * m * m for m in range(1, N)],
}
def cum(L):
    out, t = [], 0
    for x in L:
        t += x
        out.append(t)
    return out
hits = 0
for k, L in seqs.items():
    h = (len(set(L) & mack_shell), len(set(L) & mack_cum), len(set(cum(L)) & mack_shell), len(set(cum(L)) & mack_cum))
    hits += sum(h)
    print(k, "| equal to a Mackay shell:", len(set(L) & mack_shell),
          "| equal to a Mackay total:", len(set(L) & mack_cum),
          "| running total equal to a Mackay shell:", len(set(cum(L)) & mack_shell),
          "| running total equal to a Mackay total:", len(set(cum(L)) & mack_cum))
print("Mackay totals:", sorted(mack_cum)[:5])
euler = all((10 * n * n + 2) - 30 * n * n + 20 * n * n == 2 for n in range(1, N))
print("Euler V - E + F = 2 for every class-(n,0) triangulation, n <", N, ":", euler)
print("FINAL ok" if (hits == 0 and euler) else "FINAL FAIL: coincidences %d, Euler %s" % (hits, euler))
