# Proposition 3 of the paper, EXACT (Fractions; replaces the floating-point plane_faces.py): in a layer plane s = 8 of a c plane and
# of an h plane, for each triangle and pentagon lying in the plane, the exact shares of its area met by faces of the other side.
# Pass: c plane: triangle -> one pentagon, share 1; pentagon -> triangle 1/7 + pentagon 6/7. h plane: triangle -> one triangle,
# share 1; pentagon -> pentagons 6/7 + 1/7. Every share list sums to 1. With Claude (Anthropic), 2 Dec 2026.
import sys, copy
from collections import Counter
sys.argv, ARGS = ['contacts.py', '1', '8', '1'], []
src = open('contacts.py').read().split("def rule_of(")[0]
exec(src)
def run(word):
    P = apply_word(build(4, 11), word)
    faces = []
    for i, p in enumerate(P):
        for fc in p['Fc']:
            if all(s(v) == 8 for v in fc):
                v, d = plane_of(fc); Q = order(to2d(fc, v))
                if area2(Q) < 0: Q = Q[::-1]
                faces.append((len(fc), p['s0'] < 8, Q, p['r0']))
    res = Counter(); sums_ok = True
    for n, low, Q, r in faces:
        if r > 5: continue
        A = area2(Q); parts = []
        for n2, low2, Q2, _ in faces:
            if low2 == low: continue
            X = clip(Q, Q2)
            if len(X) >= 3 and area2(X) != 0: parts.append((n2, abs(area2(X)) / abs(A)))
        sums_ok &= sum(x for _, x in parts) == 1
        res[(n, tuple(sorted(parts)))] += 1
    return res, sums_ok
want = {'c': {(3, ((5, 1),)), (5, ((3, Fr(1, 7)), (5, Fr(6, 7))))}, 'h': {(3, ((3, 1),)), (5, ((5, Fr(1, 7)), (5, Fr(6, 7))))}}
ok = True
for name, word in (('c', 'ccc'), ('h', 'chc')):
    res, sums = run(word)
    got = set(res); ok &= got == want[name] and sums
    print(f"{name} plane: {[(k[0], [(a, str(b)) for a, b in k[1]], n) for k, n in sorted(res.items())]}; shares sum to 1: {sums}; as stated: {got == want[name]}")
print('FINAL ok' if ok else 'FINAL FAIL')
