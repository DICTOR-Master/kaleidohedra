# Proposition 5(b): the icosahedron. Reads the printed projected cones (IcoPrint.out), finds the 10 cones off the
# axis, and for the 90 ordered pairs: linear (det(a + x b) = 0 identically, with a + b phi = (U_k x V_l) . dA as in
# the Lean checker) or quadratic; (S) combination for the quadratic ones; degree-0 emptiness certificate for all.
import sys, json, re, itertools
sys.path.insert(0, '.')
from common import *
src = open('IcoPrint.out').read().split('\n')
body = '\n'.join(src); body = body[body.index('['):]
nums = list(map(int, re.findall(r'-?\d+', body)))
assert len(nums) == 20 * 18, len(nums)
ico = []
for k in range(20):
    d = nums[18*k:18*k+18]
    ico.append([((d[0], d[1]), (d[2], d[3]), (d[4], d[5])), ((d[6], d[7]), (d[8], d[9]), (d[10], d[11])),
                ((d[12], d[13]), (d[14], d[15]), (d[16], d[17]))])
Z = ((0, 0), (0, 0), (0, 0))
mid = [k for k in range(20) if all(c != Z for c in ico[k])]
print('off-axis cones', mid)
exec(open('prop5.py').read().split('def stiemke')[0])
def ab2(U, V): return [[dot(cross(U[k], V[l]), dA) for l in range(3)] for k in range(3)]
sys.argv = ['x', '0', 'c3_final.json']
exec(open('lib3.py').read())
res = []
for j in mid:
    for i in mid:
        if i == j: continue
        S = ab2(ico[j], ico[i])
        lin = all(v == 0 for v in cubic(S))
        s = None if lin else S_holds(S)
        MU = [m for m in itertools.product(range(1), repeat=6) if sum(m) == 0]
        c = solve(ico[j], ico[i])
        res.append((j, i, lin, s, c))
print('linear', sum(r[2] for r in res), 'S holds', sum(1 for r in res if r[3]), 'cert0', sum(1 for r in res if r[4] not in (None, 'round')))
json.dump({'mid': mid, 'res': res}, open('ico.json', 'w'))
# the linear pairs: emptiness certificates up to degree 2
linc = {}
for j, i, lin, s, c in res:
    if not lin: continue
    for rr in (0, 1, 2):
        MU = [m for m in itertools.product(range(rr+1), repeat=6) if sum(m) == rr]
        c = solve(ico[j], ico[i])
        if c not in (None, 'round'): linc[f'{j},{i}'] = c; break
print('linear pairs certified', len(linc), sorted(linc))
json.dump({'mid': mid, 'res': res, 'linc': linc}, open('ico.json', 'w'))
