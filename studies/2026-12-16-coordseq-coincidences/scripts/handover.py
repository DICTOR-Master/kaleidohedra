"""DICTO 16 Dec 2026 ("yes set up search"): can the heptahedra counts be brought into line by TRANSLOCATION? Each #127 piece is a core
(truncated tetrahedron) plus ONE small tetrahedron on one of the core's 4 triangles. Every small tetrahedron (void) touches several
cores; handing it to a different core gives another tiling by congruent heptahedra over the SAME atoms (cores unchanged), with
different extra contacts. Search space: a corner choice per core CLASS (layer position mod the period + orientation of the core),
4 choices each; valid iff every void is taken by exactly one core (a perfect matching cores <-> voids). For every valid choice (up to
repeats): the full contact-network sequence of every piece kind (contacts.py, exact), and whether the 4H hexagonal-layer piece and the
8H middle-cubic piece (both A403005 atoms) now have EQUAL contact sequences. Pieces rebuilt exactly from their 4 parent corners with
the formulas of every_word.py (kept corner first). With Claude (Anthropic)."""
import os, sys, itertools
from collections import defaultdict, Counter
from fractions import Fraction as Fr
RAD = float(os.environ.get('RAD', '6')); KMAX = int(os.environ.get('KMAX', '8')); MAXV = int(os.environ.get('MAXV', '50'))
sys.argv = [sys.argv[0], '3', str(RAD), str(KMAX)]
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
def corners_of(p):
    C = p['C']; c = cen(C); tris = []
    for a, b, d in itertools.combinations(C, 3):
        if all(dot(sub(x, y), sub(x, y)) == 2 for x, y in ((a, b), (a, d), (b, d))): tris.append((a, b, d))
    assert len(tris) == 4
    return [(add(c, scl(Fr(9, 5), sub(cen(t), c))), t) for t in tris]
def rebuild(K):        # K: 4 parent corners, K[0] kept
    Pp = lambda i, j: add(scl(Fr(2, 3), K[i]), scl(Fr(1, 3), K[j]))
    V = [K[0]] + [Pp(i, j) for i in (1, 2, 3) for j in range(4) if j != i]
    Fc = [[Pp(i, j) for j in range(4) if j != i] for i in (1, 2, 3)]
    Fc += [[Pp(i, j) for i in (1, 2, 3) for j in (1, 2, 3) if j != i]]
    Fc += [[K[0]] + [Pp(i, j) for i in (1, 2, 3) if i != e for j in range(4) if j != i and j != e] for e in (1, 2, 3)]
    S = [K[0]] + [Pp(i, 0) for i in (1, 2, 3)]
    return V, Fc, S
def rule_of2(P, E, per, inner):
    # as contacts.rule_of, but the key carries the piece's place along the stacking (s0 mod the period), so that pieces of different
    # core classes never share a key (a hand-over chooses per class)
    key = lambda p: (tuple(sorted(sub(v, p['c']) for v in p['V'])), p['s0'] % (4 * per))
    nb = defaultdict(list)
    for i, j in E: nb[i].append(j); nb[j].append(i)
    rule, ok = {}, True
    for i in inner:
        d = tuple(sorted(sub(P[j]['c'], P[i]['c']) for j in nb[i])); k = key(P[i])
        if k in rule and rule[k][0] != d: ok = False
        rule.setdefault(k, (d, [sub(P[j]['c'], P[i]['c']) for j in nb[i]], [key(P[j]) for j in nb[i]]))
    return rule, key, ok
WORDS = os.environ.get('WORDS', 'hc,hccc').split(',')
TARGET = {'hc': [], 'hccc': []}
for unit in WORDS:
    p = len(unit); L = 6 * p + 5; w = (unit * L)[:L - 1]
    ctx = lambda j, u=unit: ''.join(u[(m - 1) % len(u)] for m in (j - 1, j, j + 1, j + 2))
    P = apply_word(build(L, RAD), w)
    info = []
    for q in P:
        cs = corners_of(q); c = q['c']
        dirs = [sub(k, c) for k, t in cs]
        kept = next(i for i, (k, t) in enumerate(cs) if k == q['S'][0])
        cls = (q['s0'] % (4 * p) if True else 0, frozenset(dirs))
        info.append((cs, dirs, kept, cls))
    classes = sorted({x[3] for x in info}, key=lambda k: (k[0], sorted(k[1])))
    voidkey = lambda k, t: frozenset((k,) + t)
    inner = [i for i, q in enumerate(P) if 8 < q['s0'] < 4 * L - 8 and q['r0'] < RAD - 4]
    # voids met by inner cores, and which cores (all, inner or not) can take them
    takers = defaultdict(set)
    for i, (cs, dirs, kept, cls) in enumerate(info):
        for j, (k, t) in enumerate(cs): takers[voidkey(k, t)].add((i, j))
    inner_set = set(inner)
    mid = {i for i, q in enumerate(P) if 6 < q['s0'] < 4 * L - 6 and q['r0'] < RAD - 1.5}   # wider than 'inner': voids judged where all takers are present
    check_voids = [v for v, tk in takers.items() if len(tk) == 4 and all(i in mid for i, j in tk)]
    print(f'{unit}: {len(P)} pieces, {len(classes)} core classes, {len(check_voids)} voids checked; takers per void {dict(Counter(len(takers[v]) for v in check_voids))}', flush=True)
    cidx = {c: n for n, c in enumerate(classes)}
    # class choice = index of a direction in the class's sorted direction list
    dlist = {c: sorted(c[1]) for c in classes}
    valid = []
    reg = tuple(dlist[info[i][3]].index(info[i][1][info[i][2]]) for i in [next(i for i, x in enumerate(info) if x[3] == c) for c in classes])
    # backtracking over classes: a void is tested as soon as all its takers' classes are chosen (4^classes is too many for 8H)
    vt = [[(cidx[info[i][3]], info[i][1][j], dlist[info[i][3]]) for i, j in takers[v]] for v in check_voids]
    ready = defaultdict(list)
    for n, lst in enumerate(vt): ready[max(c for c, _, _ in lst)].append(n)
    def ok_void(n, ch):
        return sum(1 for c, d, dl in vt[n] if d == dl[ch[c]]) == 1
    def rec(ch):
        k = len(ch)
        if k == len(classes): valid.append(tuple(ch)); return
        for x in range(4):
            ch.append(x)
            if all(ok_void(n, ch) for n in ready[k]): rec(ch)
            ch.pop()
    rec([])
    print(f'   valid hand-overs: {len(valid)} of 4^{len(classes)} (the #127 tiling itself {"is" if reg in valid else "is NOT"} among them: control)', flush=True)
    seenseq = set()
    import random; random.seed(127); reg_first = [reg] if reg in valid else []
    sample = reg_first + random.sample([c for c in valid if c != reg], min(MAXV, len(valid) - len(reg_first)))   # control first, then a seeded sample
    for ni, choice in enumerate(sample):
        print(f'PROGRESS {ni / max(1, len(sample)):.3f} {unit} hand-over {ni + 1} of {len(sample)}', flush=True)
        Q = []
        for i, q in enumerate(P):
            cs, dirs, kept, cls = info[i]; d = dlist[cls][choice[cidx[cls]]]; j = dirs.index(d)
            K = [cs[j][0]] + [cs[m][0] for m in range(4) if m != j]
            V, Fc, S = rebuild(K)
            Q.append(dict(q, V=V, Fc=Fc, S=S))
        E = contacts_exact(Q)
        rule, key, cons = rule_of2(Q, E, p, inner)
        hexE = {(a, b) for a, b in E if len(set(Q[a]['C']) & set(Q[b]['C'])) == 6}
        rh, keyh, consh = rule_of2(Q, hexE, p, inner)
        seqs = []
        closed = all(kk in rule for v in rule.values() for kk in v[2])
        if not closed:
            print(f'   choice {choice}: neighbour rule not closed in this box (enlarge RAD); skipped', flush=True); continue
        for k0 in rule:
            cs_, _ = count(rule, k0, KMAX); hs, _ = count(rh, k0, KMAX) if k0 in rh else ([], [])
            seqs.append((tuple(hs), tuple(cs_), len(rule[k0][1])))
        sig = tuple(sorted(set(seqs)))
        if sig in seenseq: continue
        seenseq.add(sig)
        a5 = sorted({s[1] for s in seqs if list(s[0][:7]) == [1, 4, 12, 24, 42, 66, 96]})
        TARGET.setdefault(unit, []).append(a5)
        print(f'   choice {choice}: consistent {cons}; contacts per piece {sorted({s[2] for s in seqs})}; A403005 pieces contact sequences {[list(x) for x in a5]}', flush=True)
if 'hc' in TARGET and 'hccc' in TARGET:
    A = {s for L_ in TARGET['hc'] for s in L_}; B = {s for L_ in TARGET['hccc'] for s in L_}
    print('A403005 pieces: contact sequences reachable in 4H', len(A), ', in 8H', len(B), '; COMMON:', [list(x) for x in A & B])
print('survey report (no claim)')
