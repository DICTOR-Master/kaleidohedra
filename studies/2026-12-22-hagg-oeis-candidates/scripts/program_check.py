"""Check of the draft entry's Program field (22 Dec 2026). Purpose: the Python program of the draft (copied from the 18 Dec pilot,
oeis_pilot_program.py: plain BFS on diamond's atoms joined to their 4 bonded and 12 next-nearest atoms, the 16 cell faces of #138
Theorem 3 for word c) must print exactly the Data (n = 0..41, from the Theorem 4 rule). With Claude (Anthropic). Usage: program_check.py"""
def cellcontacts(N):
    fcc = [(a, b, 0) for a in (2, -2) for b in (2, -2)]
    fcc = list({p for (a, b, c) in fcc for p in ((a, b, c), (a, c, b), (c, a, b))})
    bonds = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
    def nbrs(p):
        s = 1 if p[0] % 2 == 0 else -1
        return [tuple(p[i] + v[i] for i in range(3)) for v in fcc] + [tuple(p[i] + s * v[i] for i in range(3)) for v in bonds]
    seen = {(0, 0, 0)}; shell = [(0, 0, 0)]; out = [1]
    for _ in range(N):
        new = []
        for p in shell:
            for q in nbrs(p):
                if q not in seen: seen.add(q); new.append(q)
        shell = new; out.append(len(new))
    return out
DATA = [1,16,66,156,286,456,666,916,1206,1536,1906,2316,2766,3256,3786,4356,4966,5616,6306,7036,7806,8616,9466,10356,11286,12256,13266,14316,15406,16536,17706,18916,20166,21456,22786,24156,25566,27016,28506,30036,31606,33216]
a = cellcontacts(41); print('program n = 0..41 equals Data:', a == DATA); print('FINAL ok' if a == DATA else 'FINAL FAIL')
