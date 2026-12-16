"""THE 3 SIGMA LAW, proved for every c/h stacking by a finite table (Fable for DICTO, 16 Dec 2026). Purpose: prove that in the layer
graph of the cell-contact network a walk of fewest steps to a layer can be chosen with the least cost as well, for every word (periodic
or not) and both atoms; then sigma_n(t) = 2n - kappa(t) for every n >= d(t) (Lean: CellContact.sigma_law, the general step).

Layer graph: nodes L_k (layer 2k), U_k (layer 2k + 1). Edges with (steps, cost): vertical bond L_k - U_k (1, 2); slanted bond
U_k - L_k+1 (1, 1); letter k = c: L_k - L_k+1 and U_k-1 - U_k (1, 1); letter k = h: U_k-1 - L_k+1 (1, 2). (cost = 2 - size.)

Certificate (Lean: the hypotheses of sigma_law). A pair f = (d, kappa) on the nodes with f(start) = (0, 0) and
 (a) for every edge x - y with weight g: f(y) <= f(x) + g and f(x) <= f(y) + g (both coordinates);
 (b) every node y other than the start has ONE edge x - y with f(y) = f(x) + g (both coordinates at once).
(a) gives: every walk to y has >= d(y) steps and cost >= kappa(y); (b) gives a walk with exactly d(y) steps and cost kappa(y).

The pair is built upward by the recurrence (minima coordinate by coordinate), from the three values X = f(U_k-1), Y = f(L_k), Z = f(U_k):
   f(L_k+1) = min(Z + (1,1), [letter k = c] Y + (1,1), [letter k = h] X + (1,2)),
   f(U_k+1) = min(f(L_k+1) + (1,2), [letter k+1 = c] Z + (1,1)).
Start L_0 (case A): X, Y, Z = (1,1), (0,0), (1,2). Start U_0 (case B): Y, Z = (1,2), (0,0) and X = f(U_-1) = the value f(L_1) of case A
for the same letter 0 (the mirror image: k -> -k exchanges L and U and reverses the word; the layer graph is carried to itself).
Below the start the pair is the mirror image of the upward pair of the mirrored word. Every edge has its upper end in a bilayer
k+1 >= 1 (a transition of the table, in the word or in its mirror image) or is the vertical bond at the start.

The finite check: the triple (X - Y, Z - Y) with the letter k is a state; from the four starting states the transitions reach finitely
many states (closure computed here); for every transition (state, next letter) the script checks (a) downward for the five kinds of edge
with upper end in bilayer k+1 ((a) upward holds by the minima) and (b) for L_k+1 and U_k+1; and the consistency of the two cases:
f(U_-1) = (1,1) in case A is the value f(L_1) of case B. Then, as an independent control, the pair is compared with two separate
shortest-path searches on every word of a window. With Claude (Anthropic). Usage: cc_sigma_law.py [W]   (control window: letters -W..W, default 5)"""
import sys, itertools, heapq
def add(x, g): return (x[0] + g[0], x[1] + g[1])
def cmin(vals): return (min(v[0] for v in vals), min(v[1] for v in vals))
def le(x, y): return x[0] <= y[0] and x[1] <= y[1]
def step(X, Y, Z, l, l2):
    """one bilayer up: returns (f(L_k+1), f(U_k+1), checks ok)"""
    predL = [add(Z, (1, 1))] + ([add(Y, (1, 1))] if l == 'c' else [add(X, (1, 2))])
    Ln = cmin(predL)
    predU = [add(Ln, (1, 2))] + ([add(Z, (1, 1))] if l2 == 'c' else [])
    Un = cmin(predU)
    b = Ln in predL and Un in predU                                        # (b): one predecessor gives both coordinates
    a = le(Z, add(Ln, (1, 1))) and (le(Y, add(Ln, (1, 1))) if l == 'c' else le(X, add(Ln, (1, 2)))) \
        and le(Ln, add(Un, (1, 2))) and (le(Z, add(Un, (1, 1))) if l2 == 'c' else True)   # (a) downward
    return Ln, Un, a and b
def norm(X, Y, Z, l): return (l, (X[0] - Y[0], X[1] - Y[1]), (Z[0] - Y[0], Z[1] - Y[1]))
ok = True
A0 = {l: ((1, 1), (0, 0), (1, 2)) for l in 'ch'}
B0 = {l: (step(*A0[l], l, 'c')[0], (1, 2), (0, 0)) for l in 'ch'}
ok &= all(step(*A0[l], l, 'c')[0] == step(*A0[l], l, 'h')[0] for l in 'ch')
consA = all(step(*B0[l], l, l2)[0] == (1, 1) for l in 'ch' for l2 in 'ch')       # f(U_-1) of case A = f(L_1) of case B, mirrored
print('case A start L_0: X, Y, Z =', A0['c']); print('case B start U_0: X, Y, Z =', B0, ' consistent with case A:', consA)
states = {norm(*A0[l], l): 'A' for l in 'ch'}; states.update({norm(*B0[l], l): 'B' for l in 'ch'})
todo = list(states); table = {}
while todo:
    s = todo.pop(); l, x, z = s
    for l2 in 'ch':
        Ln, Un, good = step(x, (0, 0), z, l, l2); ok &= good
        s2 = norm(z, Ln, Un, l2); table[(s, l2)] = (s2, Ln, Un, good)
        if s2 not in states: states[s2] = ''; todo.append(s2)
names = {s: f'{s[0]}{i}' for i, s in enumerate(sorted(states))}
print(f'{len(states)} states (letter k; f(U_k-1) - f(L_k); f(U_k) - f(L_k)), {len(table)} transitions; each: (a) downward and (b) checked')
for s in sorted(states): print(f'   {names[s]}: U_k-1 {s[1]}  L_k (0, 0)  U_k {s[2]}   {"start " + states[s] if states[s] else ""}')
print('transitions: state, next letter -> state; f(L_k+1) - f(L_k), f(U_k+1) - f(L_k); checks')
for (s, l2), (s2, Ln, Un, good) in sorted(table.items()): print(f'   {names[s]} {l2} -> {names[s2]}   L {Ln}  U {Un}   {"ok" if good else "FAIL"}')
ok &= consA
# independent control: the built pair against two separate shortest-path searches, all words of the window
W = int(sys.argv[1]) if len(sys.argv) > 1 else 5
def searches(word, start, lo, hi):
    E = {}
    def ad(a, b, g): E.setdefault(a, []).append((b, g)); E.setdefault(b, []).append((a, g))
    for k in range(lo, hi + 1):
        ad(('L', k), ('U', k), (1, 2)); ad(('U', k), ('L', k + 1), (1, 1))
        if word[k] == 'c': ad(('L', k), ('L', k + 1), (1, 1)); ad(('U', k - 1), ('U', k), (1, 1))
        else: ad(('U', k - 1), ('L', k + 1), (1, 2))
    res = []
    for c in (0, 1):
        best = {start: 0}; pq = [(0, start)]
        while pq:
            v, x = heapq.heappop(pq)
            if best[x] != v: continue
            for y, g in E.get(x, []):
                if v + g[c] < best.get(y, 10 ** 9): best[y] = v + g[c]; heapq.heappush(pq, (v + g[c], y))
        res.append(best)
    return res
def built(word, start_upper, top):
    X, Y, Z = (A0 if not start_upper else B0)[word[0]]; f = {('U', -1): X, ('L', 0): Y, ('U', 0): Z}
    for k in range(0, top):
        Ln, Un, _ = step(X, Y, Z, word[k], word[k + 1]); f[('L', k + 1)] = Ln; f[('U', k + 1)] = Un; X, Y, Z = Z, Ln, Un
    return f
nw = bad = 0
for letters in itertools.product('ch', repeat=2 * W + 1):
    word = {k: letters[k + W] for k in range(-W, W + 1)}; mirror = {k: word[-k] for k in word}
    for up in (False, True):
        d, kap = searches(word, ('U' if up else 'L', 0), -W + 1, W - 1); nw += 1
        f = built(word, up, 2); g = built(mirror, not up, 2)       # nodes up to bilayer 2 are settled inside the window (W >= 5)
        for (s, k), v in f.items():
            if (d[(s, k)], kap[(s, k)]) != v: bad += 1
        for (s, k), v in g.items():
            m = ('U' if s == 'L' else 'L', -k)
            if (d[m], kap[m]) != v: bad += 1
print(f'control: {nw} (word window, start) pairs, letters -{W}..{W}: built pair = the two searches at bilayers -2..2: {bad} mismatches')
print('FINAL ok (3 sigma law: certificate table complete)' if ok and bad == 0 else 'FINAL FAIL')
