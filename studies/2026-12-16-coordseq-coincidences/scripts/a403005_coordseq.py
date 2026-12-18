def coordseq(stack, k0, u0, N):
    # tetrahedral (SiC-type) net on the periodic stacking `stack` of close-packed bilayers.
    # Atom (k,x,y,u): bilayer k, in-plane point (x*a1+y*a2)/3, u = 0 lower / 1 upper atom.
    p = len(stack); L = ['ABC'.index(c) for c in stack]
    D = [(1,1), (-2,1), (1,-2)]          # the 3 shortest vectors from a point of A to B
    eps = lambda k: 1 if (L[(k+1)%p]-L[k%p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k);  return [(k,x,y,0)] + [(k+1,x+e*a,y+e*b,0) for a,b in D]
        e = eps(k-1);      return [(k,x,y,1)] + [(k-1,x-e*a,y-e*b,1) for a,b in D]
    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]
    for _ in range(N):
        front = {w for v in front for w in nbrs(v) if w not in seen}
        seen |= front; out.append(len(front))
    return out
# --- appended 18 Dec 2026 (with Claude (Anthropic)): the program of A403005 above, as published, run on 5H (ABABC) against the Hägg sum rule
if __name__ == '__main__':
    import os
    H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
    exec(src[src.index('def fast'):src.index("g['N'] = 40")], g)
    ok = all(coordseq('ABABC', k0, u0, 60) == g['fast']('ABABC', k0, u0, 60) for k0 in range(5) for u0 in (0, 1))
    print('A403005 program = Hägg sum rule for all ten 5H atoms, n <= 60:', ok); print(coordseq('ABABC', 1, 1, 50))
    print('FINAL ok' if ok else 'FINAL FAIL')
