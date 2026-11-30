# Orbits of the l = 18 shape classes under the column symmetries (1 Dec 2026, length 20 milestone 3b; with Claude (Anthropic)).
# Classes Z as in law18_terms.py (nrm-normalised four-point sets, with their half-turns). Maps: rotation (x, y) -> (-x - y, x),
# mirror (x, y) -> (y, x) (D3, same letters), and the half-turn p -> -p (with negated letters: pattern b -> -b). Checks: Z is
# closed under D3 after nrm (per far pattern), and the half-turn maps the classes of pattern b onto those of pattern -b. Reports the
# number of D3 orbits, their sizes, and the reduced count of shape values to evaluate.
import sys
src = open('law18_terms.py').read(); src = src[:src.index("LAW = {")]
exec(compile(src, "law18_terms", "exec"))
R = lambda p: (-p[0] - p[1], p[0]); M = lambda p: (p[1], p[0])
D3 = [lambda p: p, R, lambda p: R(R(p)), M, lambda p: M(R(p)), lambda p: M(R(R(p)))]
PATS = [(1, 0), (1, 2), (2, 0), (2, 1)]; Zs = {}; ok = True
for b1, b2 in PATS:
    sig = lambda j, b1=b1, b2=b2: {1: b1, 2: b2}.get(j, 0)
    ext, _ = make(sig)
    Zs[(b1, b2)] = classes(ext, 6, [2, 4]) | classes(ext, 8, [2, 4, 6])
for pat, Z in Zs.items():
    closed = all(nrm([g(p) for p in S]) in Z for S in Z for g in D3)
    orbs = {frozenset(nrm([g(p) for p in S]) for g in D3) for S in Z}
    sizes = sorted(len(o) for o in orbs)
    neg = (-pat[0] % 3, -pat[1] % 3)
    negok = {nrm([(-p[0], -p[1]) for p in S]) for S in Z} == Zs[neg]
    ok &= closed and negok
    print(f"far {pat[0]}{pat[1]}: {len(Z)} classes, D3-closed {closed}, {len(orbs)} orbits (sizes {dict((s, sizes.count(s)) for s in sorted(set(sizes)))}), half-turn onto pattern {neg[0]}{neg[1]}: {negok}")
print("FINAL ok" if ok else "FINAL FAIL")
