# DICTO 2 Dec 2026: "I conjecture that there are further stackings that we can prove for beyond the four stackings all c, all h, hc
# and hcc". Proposition 4 for EVERY stacking, by locality (with Claude (Anthropic)):
# A piece's contacts, shells to distance 2 and closed walks to length 4 involve only pieces within network distance 2, which lie
# within s-distance 2*D of it (D = the largest change of s = x - y - z along one contact). Those pieces, and how they sit, are fixed
# up to a rigid motion by the letters of the planes s = 4m within that range (Theorem 2: each layer moves rigidly; the letters
# outside the range only move everything beyond it). So listing every pattern of letters on those planes covers every stacking,
# finite or infinite, periodic or not.
# For each pattern: a box with the pattern around a middle layer, padded with c (and, as a control, padded with h: the results must
# not change); counts for every piece of the middle layer near the axis.
# Output: the table pattern -> set of (contacts, shell 2, closed walks of length 3, of length 4); and the answers:
#   (Q1) every piece in every stacking has 10 contacts;  (Q2) which patterns give shell 2 = 33 (the regular tiling's);
#   (Q3) which give the regular closed walks (0, 10, 18, 334 at lengths 1..4).
# Usage: every_stacking.py PROCESSES
import sys, itertools, math
from collections import defaultdict
from multiprocessing import Pool
MYARGS = sys.argv[1:]; sys.argv = ['contacts.py', '1', '8', '1']  # the shared code below sets its own ARGS
exec(open('contacts.py').read().split("def rule_of(")[0])
NPROC = int(MYARGS[0])
# D: largest change of s along a contact (all c and all h boxes; a turn keeps s, so D is the same in every stacking)
def maxds(word, L):
    P = apply_word(build(L, 8), word); E = contacts_exact(P)
    return max(abs(s(P[i]['c']) - s(P[j]['c'])) for i, j in E)
D = max(maxds('cccc', 5), maxds('hhhh', 5))
R = 2 * D
# the middle layer j sits in 4j - 4 < s < 4j; planes m (s = 4m) that can matter: 4m within [4j - 4 - R, 4j + R]
below = math.ceil((4 + R) / 4); above = math.floor(R / 4)
W = below + above + 1
PAD = 3
def run(args):
    pattern, pad = args
    # planes 1 .. L-1; middle layer j = PAD + below + 1 ... choose the window planes j-below .. j+above
    L = PAD + W + PAD + 1; j = PAD + below
    word = [pad] * (L - 1)
    for k, ch in enumerate(pattern): word[(j - below) + k - 1] = ch
    word = ''.join(word)
    P = apply_word(build(L, 11), word); E = contacts_exact(P)
    nb = defaultdict(list)
    for a, b in E: nb[a].append(b); nb[b].append(a)
    out = set()
    for c in range(len(P)):
        if int(P[c]['s0'] // 4) + 1 != j and not (4 * j - 4 < P[c]['s0'] < 4 * j): continue
        if not (4 * j - 4 < P[c]['s0'] < 4 * j) or P[c]['r0'] > 2.5: continue
        d = {c: 0}; fr = [c]
        for k in (1, 2):
            nf = [y for x in fr for y in nb[x] if y not in d]
            for y in nf: d[y] = k
            fr = list(dict.fromkeys(nf))
        vec = {c: 1}; cw = []
        for n in range(1, 5):
            nv_ = defaultdict(int)
            for x, m in vec.items():
                for y in nb[x]: nv_[y] += m
            vec = nv_; cw.append(vec.get(c, 0))
        out.add((len(nb[c]), sum(1 for k in d.values() if k == 2), cw[2], cw[3]))
    return pattern, pad, tuple(sorted(out))
if __name__ == '__main__':
    print(f"D = {D} (largest change of s along a contact), reach 2D = {float(R):.4f}; window: {below} planes below the middle layer's own top plane... {W} planes; patterns {2 ** W}", flush=True)
    pats = [''.join(p) for p in itertools.product('ch', repeat=W)]
    jobs = [(p, 'c') for p in pats] + [(p, 'h') for p in pats]
    res = {}
    with Pool(NPROC) as pool:
        for n, (p, pad, vals) in enumerate(pool.imap_unordered(run, jobs)):
            res[(p, pad)] = vals
            if n % 16 == 0: print(f"PROGRESS {n / len(jobs):.3f} patterns", flush=True)
    local = all(res[(p, 'c')] == res[(p, 'h')] for p in pats)
    print(f"LOCALITY control: padding with c or with h changes nothing, for every pattern: {local}")
    print("TABLE (window letters, lowest plane first -> set of (contacts, shell 2, closed walks 3, closed walks 4) over the middle layer's pieces):")
    for p in pats: print(f"   {p}: {res[(p, 'c')]}")
    q1 = all(v[0] == 10 for p in pats for v in res[(p, 'c')])
    reg = res[('c' * W, 'c')]
    same33 = [p for p in pats if all(v[1] == 33 for v in res[(p, 'c')])]
    samew = [p for p in pats if all(v[2:] == (18, 334) for v in res[(p, 'c')])]
    print(f"(Q1) every piece of every stacking touches 10 pieces: {q1}")
    print(f"(Q0) regular tiling's values: {reg}")
    print(f"(Q2) patterns where every middle piece has shell 2 = 33: {same33}")
    print(f"(Q3) patterns where every middle piece has the regular closed walks (18 at 3, 334 at 4): {samew}")
    print('FINAL ok' if local and q1 and reg == ((10, 33, 18, 334),) else 'FINAL FAIL')
