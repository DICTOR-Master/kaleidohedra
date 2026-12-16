"""Cell-contact rule, step 6 (Fable for DICTO, 16 Dec 2026). Purpose: converse test of the block-reversal reading of the coincidences.
For every environment (period <= P, every atom) and every block X of bilayers not containing the atom's own bilayer, X != reversed X,
reverse X in place. Tally by position (block opposite the atom in the period, 2*start + length = p + 2, or not) whether the cell-contact
count to n = N is kept, leaving out reversals that give the same or the mirror environment. For opposite blocks also tally by whether
the layers bordering the block (inner pair, outer pair) have equal (arrival step, deficit kappa, |w|) above and below.
With Claude (Anthropic). Usage: cc_rule_reverse.py P N"""
import sys, os
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[1:]; sys.argv = sys.argv[:1]
src = open(os.path.join(HERE, 'cc_rule_moves.py')).read(); ARGS0 = list(A)
exec(src.split('def main')[0].replace("ARGS = list(A); ", "ARGS = list(ARGS0); ").split('HERE = os.path')[0] if False else '')
src2 = src.split('def main')[0].split("ARGS = list(A);")[1]
A = list(ARGS0); ARGS = list(ARGS0); exec('src = open(os.path.join(HERE, "cc_rule_search.py")).read();' + src2)
def mirror(e):                                          # lower-atom reading of the same atom kind = mirror environment
    return e[0] + e[:0:-1]
def job(e):
    p = len(e); out = []; s0 = seq(e, N); d = None
    for st in range(1, p):
        for ln in range(2, p - st + 1):
            X = e[st:st + ln]
            if X == X[::-1]: continue
            f = e[:st] + X[::-1] + e[st + ln:]
            opp = (2 * st + ln == p + 2)
            kept = seq(f, N) == s0
            border = None
            if opp:
                if d is None: d = layerdata(e, N)
                ia, ib = 2 * st - 2, 2 * (st + ln - p) - 1; oa, ob = 2 * (st + ln) - 1, 2 * (st - p) - 2
                border = (d.get(ia) == d.get(ib), d.get(oa) == d.get(ob))
            out.append((e, f, st, ln, opp, kept, border))
    return out
def main():
    import multiprocessing as mp
    envs = sorted(set(w[k:] + w[:k] for w in words(P_) for k in range(len(w))))
    with mp.get_context('fork').Pool(16) as pool: R = [x for r in pool.map(job, envs, chunksize=4) for x in r]
    T = Counter(); B = Counter(); ex = []
    for e, f, st, ln, opp, kept, border in R:
        T[(opp, kept)] += 1
        if opp: B[(border, kept)] += 1
        if kept and not opp and len(ex) < 12: ex.append((e, f, st, ln))
    print(f'{len(envs)} environments (period <= {P_}), {len(R)} block reversals, n <= {N}')
    for k in sorted(T): print(f'   block opposite the atom: {k[0]!s:5}  count kept: {k[1]!s:5}  {T[k]}')
    print('opposite blocks, by (inner borders equal above/below, outer borders equal above/below):')
    for k in sorted(B): print(f'   borders {k[0]}  count kept: {k[1]!s:5}  {B[k]}')
    print('kept, block not opposite (first 12):', ex)
main()
