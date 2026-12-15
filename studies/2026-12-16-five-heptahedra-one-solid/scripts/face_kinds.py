"""DICTO 16 Dec 2026: "is there just a piece with all three face shapes: triangle, regular pentagon and square?" For every piece of
the piece table: its faces by number of sides, and whether any face is a square or a regular pentagon. With Claude (Anthropic)."""
import sys, os, io, contextlib, numpy as np
os.chdir('/tmp/hnet/hepta')
with contextlib.redirect_stdout(io.StringIO()):
    src = open('piece_table.py').read(); exec(src[:src.index("add('Regular tetrahedron'")] + src[src.index("add('Regular tetrahedron'"):].split('\n')[0])
    import faces_similar as FS
def regular(sg):
    return max(x for x, _ in sg) - min(x for x, _ in sg) < 1e-7 and max(a for _, a in sg) - min(a for _, a in sg) < 1e-5
n = 0; hits = []
for k, (group, solid, lab, T) in REP.items():
    H = np.array(cut(list(np.array(T))), float); F = FS.faces(H); kinds = {}
    sq = rp = 0
    for nrm, idx in F:
        sg = FS.sig(H, idx); kinds[len(idx)] = kinds.get(len(idx), 0) + 1
        if len(idx) == 4 and regular(sg): sq += 1
        if len(idx) == 5 and regular(sg): rp += 1
    n += 1
    print(f'{group:20s} {solid:30s} {lab:28s} faces {dict(sorted(kinds.items()))} squares {sq} regular pentagons {rp}')
    if sq and rp: hits.append((group, solid, lab))
print(f'{n} pieces; pieces with a triangle, a square AND a regular pentagon: {len(hits)} {hits}')
print('FINAL ok' if n >= 38 else 'FINAL FAIL')
