# which tilings found in some members are contained (corner pairs as subsets, same block, same motions count) in a tiling of
# every other member: special members add corner coincidences, so their keys are supersets (12 Dec 2026; with Claude (Anthropic))
import sys, pickle
d = pickle.load(open(sys.argv[1], 'rb')); per = d['per']
def contained(K, L):
    if K[0] != L[0] or len(K[1]) != len(L[1]): return False
    used = set()
    for (dk, pk) in K[1]:
        m = next((x for x in L[1] if x not in used and x[0] == dk and set(pk) <= set(x[1])), None)
        if m is None: return False
        used.add(m)
    return True
keys = {K for got in per for K in got}
good = []
for K in keys:
    where = [mi for mi, got in enumerate(per) if any(contained(K, L) for L in got)]
    if len(where) == len(per): good.append(K)
    print(len(where), where, K[0])
print('contained in every member:', len(good))
print('FINAL ok' if good else 'FINAL none')
