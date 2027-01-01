# Theorem 4(b): positions (middle cone j, wall w of j, middle cone i != j). The wall as a cone (Ua, Ub, 0), t3 = 1 dummy.
# Witness: positive (p, q) and positive u with p Ua + q Ub in no mirror plane and in the class of lin(V, u).
# Else certificates of degree 0, 1, 2 (exact, Q(phi) multipliers), else halves along a mirror point of the wall.
import sys, json, random, math, itertools
sys.argv = ['x', '0', 'c3_final.json']
exec(open('lib3.py').read())
random.seed(7)
Z = ((0, 0), (0, 0), (0, 0))
BD = [1, 0], [1, 1], [2, 1], [6, 0], [9, 2], [35, 0]   # bdIdx of DodBound.lean
bdG = [PB[a][b] for a, b in BD]
def inMirror(X): return any(cross(X, b) == Z for b in bdG)
WALLS = [(0, 1), (0, 2), (1, 2)]
def witness(Ua, Ub, V, tries):
    for _ in range(tries):
        R = random.choice([3, 10, 50, 300, 2000])
        p, q = random.randint(1, R), random.randint(1, R)
        W = vadd(vsm(p, Ua), vsm(q, Ub))
        if inMirror(W): continue
        s = [dot(cross(W, V[l]), dA) for l in range(3)]
        ra = [x[0] for x in s]; rb = [x[1] for x in s]
        tp = [ra[1]*rb[2]-ra[2]*rb[1], ra[2]*rb[0]-ra[0]*rb[2], ra[0]*rb[1]-ra[1]*rb[0]]
        g = math.gcd(*tp)
        if g == 0: continue
        tp = [v//g for v in tp]
        if all(v < 0 for v in tp): tp = [-v for v in tp]
        if all(v > 0 for v in tp) and sameDir(W, lin(V, tp)):
            g2 = math.gcd(p, q); return [1, p//g2, q//g2], tp
    return None
out = {}; stat = {}
for j in midI:
    for w, (a, b) in enumerate(WALLS):
        Ua, Ub = PB[j][a], PB[j][b]; U = (Z, Ua, Ub)
        for i in midI:
            if i == j: continue
            V = PB[i]; key = f'{j},{w},{i}'
            res = None
            for rr in (0, 1, 2):
                MU = [m for m in itertools.product(range(rr+1), repeat=6) if sum(m) == rr]
                s = solve(U, V)
                if s not in (None, "round"): res = ["phi%d" % rr, s]; break
                if rr == 0:
                    wt = witness(Ua, Ub, V, 3000)
                    if wt: res = ["wit", wt]; break
            if res is None:
                if any(cross(Ua, bb) == Z and cross(Ub, bb) == Z for bb in bdG): res = ["mirwall"]
                else:
                    parts = []
                    for T in ((Z, vadd(Ua, Ub), Ub), (Z, Ua, vadd(Ua, Ub))):
                        for rr in (0, 1, 2):
                            MU = [m for m in itertools.product(range(rr+1), repeat=6) if sum(m) == rr]
                            s = solve(T, V)
                            if s not in (None, "round"): parts.append(["phi%d" % rr, s]); break
                        else: parts.append(None)
                    if None not in parts and any(cross(vadd(Ua, Ub), bb) == Z for bb in bdG): res = ["halves", parts]
            out[key] = res
            k = res[0] if res else 'none'; stat[k] = stat.get(k, 0) + 1
print(stat)
print('none:', [k for k, v in out.items() if v is None][:40])
json.dump(out, open('wall.json', 'w'))
