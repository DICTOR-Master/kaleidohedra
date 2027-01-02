import sys
import json, sys, re
exec(open('gd_walls_study.py').read().split("out = {'pos'")[0].replace("src = open(sys.argv[1]).read()", "src = open(sys.argv[1]).read()"))
d = json.load(open('walls.json'))
z = [x for x in d['ww'] if x['zero']]
def neg(v): return tuple((-a, -b) for a, b in v)
cnt = 0
for x in z:
    W1, W2 = walls[x['w1']], walls[x['w2']]
    A1, B1, A2, B2 = W1[4], W1[5], W2[4], W2[5]
    # sameDir coincidences by brute force
    hit = 0
    for pp in range(1, 25):
        for qq in range(1, 25):
            v = tuple(za((A1[k][0]*pp, A1[k][1]*pp), (B1[k][0]*qq, B1[k][1]*qq)) for k in range(3))
            for p2 in range(0, 25):
                for q2 in range(0, 25):
                    if p2 == 0 and q2 == 0: continue
                    w = tuple(za((A2[k][0]*p2, A2[k][1]*p2), (B2[k][0]*q2, B2[k][1]*q2)) for k in range(3))
                    if cross(v, w) == ((0,0),(0,0),(0,0)) and pos_zp(dot(v, w)): hit += 1
    rel = 'neg' if {A2, B2} == {neg(A1), neg(B1)} else 'other'
    print(x['w1'], x['w2'], W1[0], W1[1:4], W2[0], W2[1:4], rel, 'sameDir hits', hit, 'dotAB', dot(A1, B1))
    cnt += hit
print('total', cnt)
