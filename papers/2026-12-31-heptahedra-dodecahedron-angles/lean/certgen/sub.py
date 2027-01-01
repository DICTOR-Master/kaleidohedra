# The 12 pairs whose cones share a mirror segment beta = gamma: certificates on the two halves t2 > t3, t3 > t2.
import sys; sys.argv = ['x', '1', 'c3_r2.json']
exec(open('lib3.py').read())
out = json.load(open('c3_r2.json'))
def half(T, h):
    U1, U2, U3 = T
    return (U1, vadd(U2, U3), U3) if h == 0 else (U1, U2, vadd(U2, U3))
for k in [k for k, v in out.items() if v is None]:
    j, i = map(int, k.split(','))
    parts = []
    for h in (0, 1):
        for rr in (0, 1, 2):
            MU = [m for m in itertools.product(range(rr+1), repeat=6) if sum(m) == rr]
            s = solve(half(PB[j], h), PB[i])
            if s not in (None, 'round'): parts.append(['phi%d' % rr, s]); break
        else: parts.append(None)
    print(k, [p[0] if p else None for p in parts])
    out[k] = ['halves', parts]
json.dump(out, open('c3_final.json', 'w'))
