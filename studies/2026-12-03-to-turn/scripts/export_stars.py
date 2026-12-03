# Export the c and h stars (48 one-third corners each, with their cell kind T/O) for the rotatable render. With Claude (Anthropic).
import json, sys
src = open('to_turn.py').read(); exec(src[:src.index('WORDS = ')])
from math import sqrt
def cart(p): return [float(p[0]) / 3 + float(p[1]) / 6, float(p[1]) / 3 * sqrt(3) / 2, float(p[2]) * sqrt(2 / 3)]
out = {}
for name, w in (('c', 'ccccc'), ('h', 'hhhhh')):
    P = positions(w); S = atoms_of(P); C = cells(S); k = len(P) // 2
    ou, ov = OFF[P[k]]; X = (ou, ov, k)
    corners = []
    for kind, V in C:
        if X not in V: continue
        Z = centre(V)
        for f in faces(kind, V):
            if X not in f: continue
            pts = [X, Z] + [w_ for w_ in f if w_ != X]
            corners.append({'kind': kind, 'v': [cart(tuple(Fr(y[i] - X[i]) / 3 for i in range(3))) for y in pts]})
    out[name] = corners
    print(name, len(corners), sum(c['kind'] == 'T' for c in corners), 'T corners')
json.dump(out, open('../data/stars.json', 'w'))
print('FINAL ok' if all(len(v) == 48 for v in out.values()) else 'FINAL FAIL')
