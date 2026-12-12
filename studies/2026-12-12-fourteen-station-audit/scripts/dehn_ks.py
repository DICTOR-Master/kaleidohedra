# Dehn invariants of the two Keystone Frustrua, D′ ⊂ KS and KS ⊂ ID (#132 Theorem 5 for the fourteen-station rows), exact in
# Q(sqrt5) with the library of study 2026-12-08-frustruus-additions (dehn_lib, frust_lib). D is additive: D(A ⊂ B) = D(B) − D(A).
# Controls: the two add up to the published D′ ⊂ ID Frustruus's invariant; the cube gives 0. With Claude (Anthropic).
import os, sys, json
FA = '~/k-research/studies/2026-12-08-frustruus-additions/scripts'
sys.path.insert(0, FA)
from frust_lib import *  # noqa
from dehn_lib import *   # noqa
ST = '~/k-research/studies/'
Dg = json.load(open(os.path.join(FA, '..', 'data', 'cycle12.json')))
S = {k: dec(Dg[k]) for k in ['Dp', 'ID']}
S['KS'] = dec(json.load(open(ST + '2026-12-10-loose-step-dprime-id/data_keystone_exact.json'))['KS'])
EL = {k: edge_list(hull(v)) for k, v in S.items()}
C, Lg = Classes(), Lengths()
def neg(el): return [(-w, q, c2, s) for w, q, c2, s in el]
def clean(D): return {k: {l: v for l, v in d.items() if v != ZERO} for k, d in D.items() if any(v != ZERO for v in d.values())}
cube = [tuple(Q(c) for c in s) for s in itertools.product((1, -1), repeat=3)]
ok = dehn_full(edge_list(hull(cube)), C, Lg) == {}
print('control: D(cube) = 0:', ok)
D1 = clean(dehn_full(EL['KS'] + neg(EL['Dp']), C, Lg)); D2 = clean(dehn_full(EL['ID'] + neg(EL['KS']), C, Lg))
D12 = clean(dehn_full(EL['ID'] + neg(EL['Dp']), C, Lg))
summ = {}
for D in (D1, D2):
    for k, d in D.items():
        for l, v in d.items(): summ.setdefault(k, {}); summ[k][l] = summ[k].get(l, ZERO) + v
c = clean(summ) == D12; ok &= c
print('D(D′ ⊂ KS)', '= 0' if D1 == {} else '≠ 0', '; classes', sorted(str(k) for k in D1))
print('D(KS ⊂ ID)', '= 0' if D2 == {} else '≠ 0', '; classes', sorted(str(k) for k in D2))
print('control: the two add up to D(D′ ⊂ ID):', c, '; D(D′ ⊂ ID)', '= 0' if D12 == {} else '≠ 0')
# the 31 planes (#132 Theorem 6): angle classes reachable by pieces with faces only in the 31 icosahedral planes
from q5 import phipow
PHI_ = PHI; IP = PHI - 1
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
I0 = [roll((Q(0), PHI_ * a, Q(b)), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
D0 = [tuple(Q(c) for c in s_) for s_ in itertools.product((1, -1), repeat=3)] + [roll((Q(0), IP * a, PHI_ * b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
dirs = [tuple(v) for v in I0] + [tuple(v) for v in D0] + ih_mirrors() + [tuple(-x for x in n) for n in ih_mirrors()]
reach = set()
for u, v in itertools.combinations(dirs, 2):
    d = dot(u, v); c2 = d * d / (dot(u, u) * dot(v, v)); sg = d.sign()
    if c2 == Q(1) or c2 == ZERO or in_Qpi(c2): continue
    V = angle_vector(c2, sg)
    if V is not None: reach |= {('G',) + P for P in V}; continue
    t = C.add(c2, sg)
    if t is not None and t[0] != 'flag': reach.add(t[0])
for name, D in (('D′ ⊂ KS', D1), ('KS ⊂ ID', D2), ('D′ ⊂ ID (published)', D12)):
    print(name, ': classes outside the 31-plane classes:', sorted(str(k) for k in D if k not in reach))
print('FINAL ok' if ok else 'FINAL FAIL')
