# Second, INDEPENDENT count of the paper's sequences (DICTO 2 Dec 2026: "continue with independent counts"; with Claude (Anthropic)).
# contacts.py counted on the infinite tiling built from a neighbour rule taken from a box. Here: no rule. One large exact box per
# stacking, contacts by exact coplanar clipping, then plain counting in that finite graph: shells by BFS and closed walks by vector
# propagation, ONLY at pieces whose whole reach is complete: every piece within network distance ceil(n/2) (walks) or d - 1 (shells)
# of the centre lies at least one contact step inside the box (so it has all its neighbours in the box).
# Pass: the terms equal those of contacts.out (regular tiling and all h) as far as they are complete here. Negative control: a
# centre too near the rim gives smaller counts (the check of completeness is not vacuous).
# Usage: walks_box.py LAYERS RADIUS NMAX
import sys, ast
from collections import defaultdict
MYARGS = sys.argv[1:]; sys.argv = ['contacts.py', '1', '8', '1']  # the shared code below sets its own ARGS
exec(open('contacts.py').read().split("def rule_of(")[0])
L, RAD, NMAX = int(MYARGS[0]), float(MYARGS[1]), int(MYARGS[2])
ref = {}
for line in open('contacts.out'):
    for name in ('all c', 'all h'):
        if line.startswith(name + ' ('): cur = name
    if 'kind with planes' in line:
        cs = ast.literal_eval(line.split('coordination ')[1].split('; closed')[0]); cw = ast.literal_eval(line.split('closed walks ')[1])
        ref.setdefault(cur, (cs, cw))
ok = True
for name, unit in (('all c', 'c'), ('all h', 'h')):
    w = unit * (L - 1)
    P = apply_word(build(L, RAD), w)
    E = contacts_exact(P)
    nb = defaultdict(list)
    for i, j in E: nb[i].append(j); nb[j].append(i)
    step = max(float(dot(sub(P[i]['c'], P[j]['c']), sub(P[i]['c'], P[j]['c']))) ** 0.5 for i, j in E)
    # complete = all neighbours present: the piece is at least one step (plus the piece's own size) inside the box
    complete = lambda i: P[i]['r0'] < RAD - step - 3 and step + 3 < P[i]['s0'] < 4 * L - step - 3
    def dist_from(c, kmax):
        d = {c: 0}; fr = [c]
        for k in range(1, kmax + 1):
            nf = [y for x in fr for y in nb[x] if y not in d]
            for y in nf: d[y] = k
            fr = list(dict.fromkeys(nf))
        return d
    centres = sorted(range(len(P)), key=lambda i: abs(P[i]['s0'] - 2 * L) + P[i]['r0'])[:2]
    for c in centres:
        d = dist_from(c, NMAX)
        good_w = max([n for n in range(NMAX + 1) if all(complete(x) for x, k in d.items() if k <= (n + 1) // 2)] or [-1])
        good_s = max([n for n in range(NMAX + 1) if all(complete(x) for x, k in d.items() if k <= n - 1)] or [-1])
        shells = [sum(1 for k in d.values() if k == n) for n in range(good_s + 1)]
        vec = {c: 1}; cw = [1]
        for n in range(1, good_w + 1):
            nv_ = defaultdict(int)
            for x, m in vec.items():
                for y in nb[x]: nv_[y] += m
            vec = nv_; cw.append(vec.get(c, 0))
        rs, rw = ref[name]
        agree = shells == rs[:len(shells)] and cw == rw[:len(cw)]
        ok &= agree and good_w >= 8 and good_s >= 5
        print(f"{name}: {len(P)} pieces, longest contact {step:.4f}; centre {c}: shells complete to {good_s}: {shells}; closed walks complete to {good_w}: {cw}; equal to contacts.out: {agree}", flush=True)
    # negative control: a centre near the rim, counted anyway, must fall short of the reference
    rim = max((i for i in range(len(P)) if not complete(i) and abs(P[i]['s0'] - 2 * L) < 4), key=lambda i: P[i]['r0'])
    d = dist_from(rim, 3); sh = [sum(1 for k in d.values() if k == n) for n in range(4)]
    neg = sh != ref[name][0][:4]; ok &= neg
    print(f"   NEGATIVE: a rim piece's shells {sh} differ from the reference {ref[name][0][:4]}: {neg}", flush=True)
    print(f"PROGRESS {0.5 if name == 'all c' else 1.0} {name}", flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
