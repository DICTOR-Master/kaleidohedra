"""Exact corners of the 600-cell and the 120-cell in Q(sqrt5), in ONE symmetry frame (the 120-cell's cell centres are the
600-cell's corner directions)."""
import itertools, sys, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI
EVEN = [p for p in itertools.permutations(range(4)) if sum(1 for i in range(4) for j in range(i + 1, 4) if p[i] > p[j]) % 2 == 0]
def signed(base):
    out = set()
    for sg in itertools.product((1, -1), repeat=4):
        out.add(tuple(b * s for b, s in zip(base, sg)))
    return out
def allperm(base): return set(q for p in itertools.permutations(base) for q in signed(p))
def evenperm(base): return set(q for p in EVEN for q in signed(tuple(base[i] for i in p)))
def v600():
    h = Fr(1, 2); ip = PHI - 1
    V = allperm((Q5(1), Q5(0), Q5(0), Q5(0))) | signed((Q5(h),) * 4) | evenperm((PHI * h, Q5(h), ip * h, Q5(0)))
    return sorted(V, key=lambda v: tuple(float(x) for x in v))
def v120():
    ip = PHI - 1; ip2 = ip * ip; p2 = PHI * PHI; s5 = Q5(0, 1); z = Q5(0)
    V = (allperm((z, z, Q5(2), Q5(2))) | allperm((Q5(1), Q5(1), Q5(1), s5)) | allperm((ip2, PHI, PHI, PHI)) | allperm((ip, ip, ip, p2))
         | evenperm((z, ip2, Q5(1), p2)) | evenperm((z, ip, PHI, s5)) | evenperm((ip, Q5(1), PHI, Q5(2))))
    return sorted(V, key=lambda v: tuple(float(x) for x in v))
if __name__ == '__main__':
    A, B = v600(), v120()
    print(len(A), len(B), set(sum((x * x for x in v), Q5(0)) for v in A), set(sum((x * x for x in v), Q5(0)) for v in B))
    for w in A[:3] + [A[len(A) // 2]]:
        hs = [sum((a * b for a, b in zip(w, v)), Q5(0)) for v in B]; mx = max(hs, key=float)
        print(w, 'top layer of the 120-cell:', sum(1 for x in hs if x == mx))
