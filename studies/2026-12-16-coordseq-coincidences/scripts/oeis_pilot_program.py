# Candidate OEIS program (18 Dec 2026), checked against cc_rule.predict('c') to n = 30 and against the g.f. With Claude (Anthropic).
def cellcontacts(N):
    # diamond atoms: integer points, all coordinates even with sum = 0 mod 4, or all odd with sum = 1 mod 4
    fcc = [(a, b, 0) for a in (2, -2) for b in (2, -2)]
    fcc = list({p for (a, b, c) in fcc for p in ((a, b, c), (a, c, b), (c, a, b))})   # the 12 second neighbours
    bonds = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]                       # the 4 bonded neighbours
    def nbrs(p):
        s = 1 if p[0] % 2 == 0 else -1
        return [tuple(p[i] + v[i] for i in range(3)) for v in fcc] + [tuple(p[i] + s * v[i] for i in range(3)) for v in bonds]
    seen = {(0, 0, 0)}; shell = [(0, 0, 0)]; out = [1]
    for _ in range(N):
        new = []
        for p in shell:
            for q in nbrs(p):
                if q not in seen: seen.add(q); new.append(q)
        shell = new; out.append(len(new))
    return out
if __name__ == '__main__':
    import sys, os
    H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'cc_rule.py')).read(); g = {}
    sys.argv = [sys.argv[0]]; exec(src[:src.index('args = sys.argv')], g)
    N = 30; a = cellcontacts(N); r = g['predict']('c', 0, 0, N)
    from fractions import Fraction
    gf = [1, 13, 21, 5]; ser = [sum(gf[j] * (n - j + 2) * (n - j + 1) // 2 for j in range(4) if j <= n) for n in range(N + 1)]
    print('program:', a[:12]); print(f'program = rule to n = {N}: {a == r}; g.f. (1+13x+21x^2+5x^3)/(1-x)^3 = rule: {ser == r}')
    print('FINAL ok' if a == r and ser == r else 'FINAL FAIL')
