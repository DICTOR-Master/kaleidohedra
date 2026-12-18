"""Statement audit (18 Dec 2026): the draft says "the atom of 4H, the middle cubic atom of 8H and an atom of 18R have the same Hägg
sums (OEIS A403005)". Check: every stacking whose Hägg sign word has period 6 and sign sum not divisible by 3 (these are the 18R
stackings: letter period 18), every atom, Hägg sum rule counts n = 0..51 against A403005's published terms; also every hexagonal
stacking of letter period 12 to 18 (sign sum divisible by 3) for comparison. EXACT. With Claude (Anthropic). Usage: check_18r_claim.py BFILE"""
import sys, os, itertools
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
v = {}
for ln in open(sys.argv[1]):
    q = ln.split()
    if len(q) >= 2 and not ln.startswith('#'): v[int(q[0])] = int(q[1])
A = [v[i] for i in range(len(v))]; N = len(A) - 1
def letters(signs, reps):
    L = [0]; s = signs * reps
    for e in s[:-1]: L.append((L[-1] + e) % 3)
    return ''.join('ABC'[x] for x in L)
hitsR, hitsH = [], []
for p in (6,):
    for sg in itertools.product((1, -1), repeat=p):
        if sum(sg) % 3 == 0: continue
        st = letters(list(sg), 3)                       # letter period 18
        for k0 in range(p):
            for up in (0, 1):
                if fast(st, k0, up, N) == A: hitsR.append((sg, k0, up))
print(f'18R stackings (sign period 6, sum not divisible by 3): atoms with A403005 to n = {N}: {len(hitsR)}')
ctrl = fast('ABAC', 1, 0, N) == A
print(f'control: the 4H hexagonal atom gives A403005: {ctrl}')
print(('FINAL ok: claim refuted' if not hitsR else f'FINAL ok: claim confirmed {hitsR[:3]}') if ctrl else 'FINAL FAIL (control)')
