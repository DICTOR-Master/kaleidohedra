# A score that composes itself from the Penta-die film. DICTO 6 Dec 2026: earlier "music based on Tubular Bells that composes itself";
# then "perhaps we could do something with the musical theory we investigated to do with heptahedra, chords etc."; and the style he
# hears: "Philip Glass minimalism and Tubular Bells tones and harmony". With Claude (Anthropic).
# ORIGINAL: no melody, motif, progression or arrangement of any existing work is quoted or imitated. Every pitch is a computed tone
# (times a power of two): the Neumann tones of the four Penta-die heptahedra and of their flip pairs (tones.py, true size).
#
# Pitches. Tone k of a shape (k = 1..8) = ANCHOR x sqrt(lambda_k / lambda_1(R)), true size; A' and B' (mirror images) = A and B.
# ANCHOR (the R piece's lowest tone, 220 Hz) is the one free number (the size of the room). Chords are chosen among these tones (octave
# placed into one register) as the most consonant sets: every interval scored by its distance in cents from the nearest simple just
# interval (1/1, 2/1, 3/2, 4/3, 5/4, 8/5, 6/5, 5/3), plus a small cost for the less simple ones and a large one for near-unisons.
# Harmony moves slowly: a new chord only when a new kind enters (one note changes), when the flips come (an answering chord of pair
# tones), at each shell (two notes change), and the close (the fullest chord: the last chord with its answering chord).
# Process (minimalist, in the manner DICTO named): a steady pulse of PULSE s; each line is a short arpeggiated figure on the current
# chord; a line sounds on its beat when a piece of the film lands in that beat (locked to the placements), and keeps repeating, softer
# and softer, while nothing lands (from the body on); figures grow by one note as pieces are added (additive) and only at the end of a
# phrase, so each phrase repeats whole; lines accumulate: body = one bell line, flips = an answering line on the off-beat, each shell
# adds a line (higher, other figure lengths). Reversal: every lift-off plays a time-reversed bell and steps the figures BACKWARDS, and
# the figures shrink as pieces leave (subtractive); landing again runs them forward. Close: the fullest chord struck and left to decay.
# Timbre: a struck bell made of the shape's own tones (the chord note = one of its tones, brought out; the others softly with it,
# higher ones dying sooner) over a soft sustained bed of the current chord. Stereo: each line its place, nudged by where the pieces
# land on screen; simple noise-tail reverb; slow levelling; -1 dBFS.
# Usage: score.py TONES.json EVENTS.json OUT_PREFIX [START DUR]   (START DUR: a short excerpt, film seconds)
import sys, json, itertools, zlib, numpy as np
from scipy.signal import fftconvolve, butter, sosfiltfilt, welch
from scipy.io import wavfile
SR, ANCHOR, PULSE = 48000, 220.0, 0.25
# --bowls (DICTO on v4: "a little more overtone-chant feeling, like singing bowls or overtone chants in Tibet"): singing-bowl timbre
# (the shape's own tones, each a pair of slightly detuned partials beating 0.5-3 Hz, very long decay), rubbed bowls on the held
# chords, a soft drone on the current chord's lowest tone, an overtone-chant voice on it, and a softer pulse.
# --palindrome (film v4: 0-120 s forward, then the same film backwards): the forward score, then the same sound reversed in time.
FLAGS = {a for a in sys.argv[1:] if a.startswith('--')}; ARGS = [a for a in sys.argv[1:] if not a.startswith('--')]
BOWLS, PAL = '--bowls' in FLAGS, '--palindrome' in FLAGS
# --ground=FILE (DICTO 6 Dec): the seventh piece, the Penta-die's symmetry heptahedron, as the great ground bowl at the turning points
GROUND = next((a.split('=', 1)[1] for a in FLAGS if a.startswith('--ground=')), None)
# --exact (DICTO 6 Dec: "the opening felt generalised"): where landings are sparse, every piece strikes its own bowl exactly at its
# landing (attack peak on the landing time), its kind's own tones (a flip its pair's); the pulse and grouping only where dense
EXACT = '--exact' in FLAGS
ATT_SMALL = 0.010                                                              # the small bowl's attack (raised cosine to its peak)
tones_path, ev_path, OUT = ARGS[:3]
EXC = (float(ARGS[3]), float(ARGS[4])) if len(ARGS) > 4 else None
T = json.load(open(tones_path))['shapes']; E = json.load(open(ev_path))
T_END, TURNS, KINDS, REV = E['T_END'], E['turns'], E['kinds'], E['REV']
PASS = ['first', 'ring', 'body', 'flips', 'shell1', 'shell2', 'shell3', 'cap']
KEY = {'R': 'R', 'S': 'S', 'A': 'A', 'B': 'B', 'A_TWIN': 'A', 'B_TWIN': 'B'}
rng = np.random.default_rng(20261206)
l1R = T['R']['lambda_true'][1]
TONE = {(K, r): ANCHOR * np.sqrt(np.array(T[K + (' pair' if r else '')]['lambda_true'][1:9]) / l1R) for K in 'RSAB' for r in (0, 1)}
LOG = []
def log(s): print(s, flush=True); LOG.append(s)

# ---------------- harmony: the most consonant sets among the computed tones ----------------
JUST = [(0, 0), (1200, 0), (701.955, 2), (498.045, 2), (386.314, 4), (813.686, 4), (315.641, 5), (884.359, 5)]   # (cents, cost)
def icost(c):
    c = c % 1200; d = min(abs(c - j) + w for j, w in JUST + [(1200 + 0, 0)])
    return d + (80 if 8 < c < 120 or 1080 < c < 1192 else 0)                  # near-unison or near-octave rub: beating
NOTES = [(K, r, k) for r in (0, 1) for K in 'RSAB' for k in range(1, 9)]
def freq(n): return TONE[(n[0], n[1])][n[2] - 1]
def placed(n, lo=ANCHOR * 0.75):                                              # octave placed into [lo, 2 lo)
    f = freq(n); j = int(np.floor(np.log2(lo / f))) + 1 if f < lo else -int(np.floor(np.log2(f / lo))); f2 = f * 2.0 ** j
    while f2 >= 2 * lo: f2 /= 2; j -= 1
    while f2 < lo: f2 *= 2; j += 1
    return f2, j
CENTS = {n: 1200 * np.log2(placed(n)[0] / ANCHOR) for n in NOTES}
C = np.array([[icost(CENTS[a] - CENTS[b]) for b in NOTES] for a in NOTES]); IDX = {n: i for i, n in enumerate(NOTES)}
def chord_cost(ix):
    pc = [C[a, b] for a, b in itertools.combinations(ix, 2)]; return np.mean(pc) + 0.5 * np.max(pc)
def best(pool, size, prev=(), common=0, must=(), extra=()):
    """the most consonant `size` notes of pool (cost of the chord together with `extra`), keeping exactly `common` notes of prev and
    holding a note of a `must` kind if given; no two notes closer than 70 cents (octaves folded): no doubled or beating pitch"""
    pool = [n for n in pool if n[2] <= 6]                                       # the six lowest tones of each shape (the clearest)
    P = np.array([IDX[n] for n in pool]); X = np.array([IDX[n] for n in extra], int)
    cb = np.array(list(itertools.combinations(range(len(pool)), size))); ix = P[cb]
    keep = np.ones(len(cb), bool)
    pc = np.array([CENTS[n] % 1200 for n in NOTES])
    for i, j in itertools.combinations(range(size), 2):
        d = np.abs(pc[ix[:, i]] - pc[ix[:, j]]); keep &= np.minimum(d, 1200 - d) >= 70
    if prev: keep &= np.isin(ix, [IDX[n] for n in prev]).sum(1) == common
    if must: keep &= np.isin(ix, [IDX[n] for n in NOTES if n[0] in must]).any(1)
    ix = ix[keep]; full = np.hstack([ix, np.repeat(X[None, :], len(ix), 0)]) if len(X) else ix
    pairs = list(itertools.combinations(range(full.shape[1]), 2))
    pcst = np.stack([C[full[:, i], full[:, j]] for i, j in pairs], 1)
    cost = pcst.mean(1) + 0.5 * pcst.max(1); k = int(np.argmin(cost))
    return tuple(sorted((NOTES[i] for i in ix[k]), key=lambda n: CENTS[n])), float(cost[k])
def describe(ch):
    root = CENTS[ch[0]]; parts = [f"cost {chord_cost([IDX[n] for n in ch]):.1f}:"]
    for n in ch:
        c = (CENTS[n] - root) % 1200; j = min(JUST, key=lambda x: abs(c - x[0]))
        parts.append(f"{n[0]}{' pair' if n[1] else ''} tone {n[2]} ({c:.1f} c; just {j[0]:.0f} {c - j[0]:+.1f})")
    return ', '.join(parts)

# ---------------- the film's moments ----------------
ev = E['events']
if 'loop' in E:                                                                # the loop film: score the forward half (types 0-2)
    ev = [e for e in ev if e[5] < 10 and e[0] <= T_END]
    TURNS = TURNS + [[max(e[0] for e in ev if e[5] in (0, 2)), T_END]]         # the close: from the last landing to the turning point
def first_t(pred): L = [e[0] for e in ev if pred(e)]; return min(L) if L else None
t_first = first_t(lambda e: e[5] == 0)
entry = sorted((first_t(lambda e, K=K: e[5] == 0 and e[2] == 0 and KEY[KINDS[e[1]]] == K), K) for K in 'RSAB')
t_flips = first_t(lambda e: PASS[e[3]] == 'flips')
t_shell = [first_t(lambda e, p=p: PASS[e[3]] == p and e[5] == 0) for p in ('shell1', 'shell2', 'shell3', 'cap')]
TC = TURNS[-1][0]                                                              # the close: the last turn
body_t0 = first_t(lambda e: PASS[e[3]] == 'body')
pieces = [(K, 0) for K in 'RSAB']
changes = []                                                                   # (time, main chord, answer chord)
main, _ = best([n for n in NOTES if n[0] == 'R' and n[1] == 0], 3); changes.append((t_first, main, None))
log(f'chord at {t_first:.2f} s (R only): {describe(main)}')
present = {'R'}
for t, K in entry:
    if K in present: continue
    present.add(K); main, _ = best([n for n in NOTES if n[0] in present and n[1] == 0], 3, prev=main, common=2, must=(K,))
    changes.append((t, main, None)); log(f'chord at {t:.2f} s ({K} enters): {describe(main)}')
main, _ = best(NOTES, 3)                             # the flips (pair tones now present): a new chord, and its answer
ans, _ = best([n for n in NOTES if n[1] == 1], 3, extra=main); changes.append((t_flips, main, ans))
log(f'flips at {t_flips:.2f} s: chord {describe(main)}; answer (pair tones) {describe(ans)}  | with the chord: cost {chord_cost([IDX[n] for n in main + ans]):.1f}')
for si, t in enumerate(t_shell):
    if t is None: continue
    main, _ = best(NOTES, 3, prev=main, common=1); ans, _ = best([n for n in NOTES if n[1] == 1], 3, prev=ans, common=1, extra=main)
    changes.append((t, main, ans)); log(f'shell {si + 1} at {t:.2f} s: chord {describe(main)}; answer {describe(ans)}')
full = tuple(sorted(set(main + ans), key=lambda n: CENTS[n]))                 # the fullest: the last chord with its answer (pieces and pairs)
changes.append((TC, full, None))
log(f'close at {TC:.2f} s, the fullest chord: {describe(full)}')
def chord_at(t):
    c = changes[0]
    for x in changes:
        if x[0] <= t + 1e-9: c = x
    return c

# ---------------- the process: lines, beats, figures ----------------
# line: (name, passages whose landings start it, beat offset, octave layer, chord source, figure, largest figure length, pan, level)
LINES = [('body bell', ('first', 'ring', 'body'), 0.0, 1, 'main', 'up', 8, -0.15, 1.00),
         ('flip answer', ('flips',), 0.5, 1, 'ans', 'down', 6, 0.35, 0.85),
         ('shell 1', ('shell1',), 0.0, 2, 'main', 'updown', 6, -0.45, 0.65),
         ('shell 2', ('shell2',), 0.5, 2, 'ans', 'up', 5, 0.5, 0.55),
         ('shell 3', ('shell3',), 0.0, 4, 'main', 'down', 7, -0.3, 0.42),
         ('shell 4', ('cap',), 0.5, 4, 'ans', 'updown', 4, 0.2, 0.38)]
def figure(kind, chord, L):
    N = [(n, 0) for n in chord] + [(n, 1) for n in chord]                       # the chord over two octaves: (note, extra octave)
    up = N[:L]
    if kind == 'up': return up
    if kind == 'down': return up[::-1]
    return up + up[-2:0:-1] if L > 2 else up
LEVEL_EXACT = {'first': 1.0, 'ring': 0.95, 'body': 0.85, 'flips': 0.75, 'shell1': 0.7, 'shell2': 0.65, 'shell3': 0.6, 'cap': 0.6}
rev_a, rev_d = REV['t0'], REV['t0'] + REV['back'] + REV['hold'] + REV['fwd']
def tau_free(t):                                                               # repeating while nothing lands: from the body on
    if body_t0 is None or t < body_t0 or rev_a <= t <= rev_d or t >= TC: return 0.0
    return 2.5 * np.clip((t - body_t0) / 8, 0, 1)
notes = []                                                                     # (time, note, octave multiplier, gain, pan, reversed, line)
ET = np.array([e[0] for e in ev]); order = np.argsort(ET, kind='stable'); ET = ET[order]; EV = [ev[i] for i in order]
t_on_line = [first_t(lambda e, s=L[1]: PASS[e[3]] in s and e[5] == 0) for L in LINES]
for li, (name, starts, off, octv, src, fig, Lmax, pan0, lev) in enumerate(LINES):
    t_on = t_on_line[li]
    if t_on is None: continue
    own = {PASS.index(p) for p in starts}; tot = sum(1 for e in ev if e[3] in own and e[5] == 0)
    count, idx, L, last_t = 0, 0, 1, -1e9
    b = int(np.floor(t_on / PULSE - off)) - 1
    while True:
        b += 1; t = (b + off) * PULSE
        if t >= TC: break
        i0, i1 = np.searchsorted(ET, t - PULSE, 'right'), np.searchsorted(ET, t, 'right')
        E_b = [e for e in EV[i0:i1] if e[0] >= t_on - 1e-9]                     # the pieces landing in this beat (sounding on it)
        for e in E_b:
            if e[3] in own: count += -1 if e[5] == 1 else 1
        target = 1 + int(round((Lmax - 1) * (max(count, 0) / tot) ** 0.7))     # additive / subtractive: pieces of this line in place
        newer = sum(1 for x in t_on_line[li + 1:] if x is not None and x <= t)
        g_line = lev * (0.6 if newer else 1.0)
        px = 0.0
        if E_b:
            reverse = sum(e[5] == 1 for e in E_b) > len(E_b) / 2
            act = min(1.0, 0.55 + 0.2 * np.log10(len(E_b))); last_t = t; px = float(np.mean([e[6] for e in E_b]))
        else:
            tf = tau_free(t)
            if tf <= 0: continue
            act = 0.7 * np.exp(-(t - last_t) / tf); reverse = False
            if act < 0.06: continue
        ch = chord_at(t); chord = ch[2] if src == 'ans' and ch[2] else ch[1]
        F = figure(fig, chord, min(L, 2 * len(chord)))
        if idx % len(F) == 0 or reverse: L = target                              # the figure changes only at a phrase's end
        F = figure(fig, chord, min(L, 2 * len(chord)))
        n, xo = F[idx % len(F)]
        notes.append((t, n, 2.0 ** (placed(n)[1] + xo) * octv, g_line * act * (0.45 if BOWLS else 1.0), float(np.clip(pan0 + 0.25 * px, -0.8, 0.8)), reverse, li))
        idx += -1 if reverse else 1
for t, ch, a in changes[1:-1]:                                                 # a deep bell on each change of chord
    if t >= body_t0: notes.append(((t - ATT_SMALL * 2.5) if EXACT else np.ceil(t / PULSE) * PULSE, ch[0], 2.0 ** (placed(ch[0])[1] - 1), 0.7, 0.0, False, -1))
for j, n in enumerate(full):                                                   # the close: the fullest chord, rolled gently
    for o, g in ((0, 0.6), (-1, 0.45)): notes.append((TC + 0.07 * j, n, 2.0 ** (placed(n)[1] + o), g, 0.6 * np.sin(2.4 * j), False, -2))
SPARSE = []
if EXACT:
    # sparse weight of each landing (forward landings and landings again): its gap to the nearer neighbouring landing; 0 below 0.10 s,
    # 1 above 0.20 s, smooth between (the fade between the two regimes); in time, the weight of the nearest landing
    LT = sorted((e for e in ev if e[5] in (0, 2)), key=lambda e: e[0]); lt = np.array([e[0] for e in LT])
    gap = np.minimum(np.diff(lt, prepend=-np.inf), np.diff(lt, append=np.inf))
    u_ = np.clip((gap - 0.10) / 0.10, 0, 1); wsp = u_ * u_ * (3 - 2 * u_)
    # each passage's opening (DICTO: the flips' first rays, the start of each shell, the cap's opening): its first landing, and the
    # landings after it (at most 6) while they are more than 0.03 s apart, always strike exactly (whole weight)
    first_of = {}
    for i, e in enumerate(LT):
        if e[5] == 0: first_of.setdefault(e[3], []).append(i)
    for ps, ix in first_of.items():
        if PASS[ps] in ('first', 'ring', 'body'): continue                     # these open sparsely: the gap rule covers them
        for j, i in enumerate(ix[:6]):
            if j > 0 and lt[i] - lt[ix[j - 1]] <= 0.03: break
            wsp[i] = 1.0
    def S_at(t): i = int(np.clip(np.searchsorted(lt, t), 1, len(lt) - 1)); return wsp[i - 1] if t - lt[i - 1] < lt[i] - t else wsp[i]
    lifts = sorted(e[0] for e in ev if e[5] == 1)
    notes = [(t, n, m, g * (1 - S_at(t)) if 0 <= li < 100 and not rv else g, p, rv, li) for (t, n, m, g, p, rv, li) in notes]
    notes = [x for x in notes if x[3] > 1e-3]
    OCT = {PASS.index(p): L[3] for L in LINES for p in L[1]}
    for e, w in zip(LT, wsp):
        if w < 0.01: continue
        K = KEY[KINDS[e[1]]]; n = (K, e[2], 1)
        notes.append((e[0] - ATT_SMALL, n, float(OCT[e[3]]), 0.9 * LEVEL_EXACT.get(PASS[e[3]], 0.6) * w, float(np.clip(0.6 * e[6], -0.8, 0.8)), False, 100))
        SPARSE.append(e[0])
    log(f'exact strikes: {len(SPARSE)} sparse landings (gap > 0.10 s, full above 0.20 s) of {len(LT)}; first {SPARSE[:6]}')
log(f'notes: {len(notes)} ({sum(x[5] for x in notes)} reversed); per line: ' + ', '.join(f'{L[0]} {sum(1 for x in notes if x[6] == i)} from {t_on_line[i] or 0:.2f} s' for i, L in enumerate(LINES) if t_on_line[i] is not None))

# ---------------- sound ----------------
W0 = max(0.0, EXC[0] - 14) if EXC else 0.0; W1 = min(T_END, EXC[0] + EXC[1]) if EXC else T_END
N = int(round((W1 - W0) * SR)); tt = W0 + np.arange(N) / SR; out = np.zeros((2, N))
def pan_gains(p): p = np.clip(p, -0.85, 0.85); return np.cos((p + 1) * np.pi / 4), np.sin((p + 1) * np.pi / 4)
_tpl = {}
def bell(n, mult):
    key = (n, round(mult, 6))
    if key in _tpl: return _tpl[key]
    f = TONE[(n[0], n[1])] * mult; fk = f[n[2] - 1]; tau1 = float(np.clip(6.0 * (fk / 220) ** -0.5, 2.2, 9.0))
    L = int(min(4.5 * tau1, 22) * SR); t = np.arange(L) / SR; h = np.zeros(L)
    for j, fj in enumerate(f):
        if fj > 9000 or fj < 30: continue
        a = (1.0 if j == n[2] - 1 else 0.2 * (j + 1) ** -0.6) / (1 + (fj / 3500) ** 2); tau = tau1 * (fk / fj) ** 0.8
        h += a * np.sin(2 * np.pi * fj * t) * np.exp(-t / tau)
    att = int(0.006 * SR); h[:att] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(att) / att)
    h[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR)); h /= np.max(np.abs(h)); _tpl[key] = h; return h
def bowl(n, mult, big):
    """a singing bowl of the shape's own tones: each tone a pair of partials detuned by 0.5-3 Hz (slow beating), very long decay"""
    key = ('bowl', n, round(mult, 6), big)
    if key in _tpl: return _tpl[key]
    r = np.random.default_rng(zlib.crc32(repr(key).encode()))                   # the same bowl every run
    f = TONE[(n[0], n[1])] * mult; fk = f[n[2] - 1]
    tau1 = float(np.clip(16.0 * (fk / 220) ** -0.35, 8, 24)) if big else float(np.clip(5.0 * (fk / 220) ** -0.4, 2.5, 7))
    L = int(min(4 * tau1, 40 if big else 16) * SR); t = np.arange(L) / SR; h = np.zeros(L)
    for j, fj in enumerate(f):
        if fj > 8000 or fj < 30: continue
        a = (1.0 if j == n[2] - 1 else 0.3 * (j + 1) ** -0.5) / (1 + (fj / 3000) ** 2); tau = tau1 * (fk / fj) ** 0.6
        b = r.uniform(0.5, 3.0)
        ph0 = 0.0 if EXACT else r.uniform(0, 2 * np.pi)   # in phase at the strike (exact): the sound peaks on the landing
        h += a * 0.5 * (np.sin(2 * np.pi * fj * t) + np.sin(2 * np.pi * (fj + b) * t + ph0)) * np.exp(-t / tau)
    att = int((0.025 if big else 0.010) * SR); h[:att] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(att) / att)
    h[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR)); h /= np.max(np.abs(h)); _tpl[key] = h; return h
groups = {}
for (t, n, mult, g, p, rv, li) in notes:
    if not (W0 - 40 <= t < W1 + (40 if rv else 0)): continue
    gl, gr = pan_gains(p); d = groups.setdefault((n, round(mult, 6), rv, li < 0, li == 100), [[], [], []]); d[0].append(t); d[1].append(g * gl); d[2].append(g * gr)
stem = np.zeros(N)                                                             # the exact strikes alone (for the onset check)
for (n, mult, rv, big, exact), (ts, gl, gr) in groups.items():
    h = bowl(n, mult, big) if BOWLS else bell(n, mult); idx = np.round((np.array(ts) - W0) * SR).astype(int)
    if rv: h = h[::-1]; idx = idx - (len(h) - 1)                                 # a reversed bell swells and ends on its beat
    lo = max(0, -idx.min()); n_ = N + len(h) + lo; tr = np.zeros((2, n_)); ok_ = idx + lo < n_
    np.add.at(tr[0], idx[ok_] + lo, np.array(gl)[ok_]); np.add.at(tr[1], idx[ok_] + lo, np.array(gr)[ok_])
    for c in (0, 1):
        y_ = fftconvolve(tr[c], h)[lo:lo + N]; out[c] += y_
        if exact: stem += y_
if GROUND:
    # the ground bowl: the symmetry heptahedron's eight tones (true size, same scale), each a pair of partials beating 0.5-3 Hz, and its
    # lowest tone an octave down for weight; very long ring (about 26 s for tone 1). Partials start in phase as cosines, so where the
    # palindrome mirrors a strike (at the loop's ends 0/240 s and at the turn 120 s) the sound is a swell into the turning point and the
    # same ring after it, with no jump and no kink: the forward half holds the strike at 0 s and, ending exactly at 120 s, the strike
    # time-reversed; the mirror turns these into the swell into 240 s and the ring after 120 s. The first piece's arrival (5 s) is struck.
    GB = np.array(json.load(open(GROUND))['tones_hz']); rg = np.random.default_rng(7)
    Lg = int(70 * SR); tg = np.arange(Lg) / SR; hg = np.zeros((2, Lg))
    parts = [(GB[0] / 2, 0.7, 30.0)] + [(f, (j + 1) ** -0.45 / (1 + (f / 3000) ** 2), 26.0 * (GB[0] / f) ** 0.5) for j, f in enumerate(GB)]
    for f, a, tau in parts:
        for c in (0, 1):
            b = rg.uniform(0.5, 3.0); hg[c] += a * 0.5 * (np.cos(2 * np.pi * f * tg) + np.cos(2 * np.pi * (f + b) * tg)) * np.exp(-tg / tau)
    hg[:, -int(4 * SR):] *= np.linspace(1, 0, int(4 * SR)); hg /= np.max(np.abs(hg))
    ramp = np.ones(Lg); ra = int(0.03 * SR); ramp[:ra] = 0.5 - 0.5 * np.cos(np.pi * np.arange(ra) / ra)
    gb_out = np.zeros_like(out)
    def place(sig, t_start, g):
        i0 = int(round((t_start - W0) * SR)); a_, b_ = max(0, i0), min(N, i0 + sig.shape[1])
        if a_ < b_: gb_out[:, a_:b_] += g * sig[:, a_ - i0:b_ - i0]
    place(hg, 0.0, 0.6)                                                       # the loop's ends (in phase: no jump at 0 s)
    place(hg * ramp, t_first - (0.03 if EXACT else 0.0), 1.0)                                            # the first piece arrives
    if PAL: place(hg[:, ::-1], T_END - (Lg - 1) / SR, 1.0)                     # ends at the turn: mirrored, it rings after 120 s
    else: place(hg * ramp, TC, 1.0)
    # kept apart from the levelling (so it is not squashed) and added after it, with the same reverb; its level is set so that its
    # first 6 s ring is 3 dB under the music's body (20-100 s): it crowns the music without covering it
# the bed: the current chord (and its answer) sustained softly, crossfading at each change; fuller in the turns
def smoothstep(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)
turn_env = np.zeros(N)
for a, b in TURNS[:-1]: turn_env = np.maximum(turn_env, smoothstep((tt - a + 0.5) / 2) * smoothstep((b + 0.5 - tt) / 2.5))
bed_level = 0.05 * smoothstep((tt - body_t0) / 6) * (1 + 1.2 * turn_env)
bed_level *= np.where(tt >= TC, 1.0 + 1.0 * smoothstep((tt - TC) / 3), 1.0)
for i, (t0, ch, a) in enumerate(changes):
    t1 = changes[i + 1][0] if i + 1 < len(changes) else T_END + 5
    env = smoothstep((tt - t0 + 1.0) / 2.0) * smoothstep((t1 + 1.0 - tt) / 2.0) * bed_level
    on = np.nonzero(env > 1e-6)[0]
    if not len(on): continue
    s0, s1 = on[0], on[-1] + 1; t = tt[s0:s1]
    for n in ch + (a or ()):
        for o, g in ((-1, 0.8), (0, 0.45)):
            f = placed(n)[0] * 2.0 ** o
            for c in (0, 1):
                w = (0.6 if a and n in a else 1.0) * g * env[s0:s1] / max(1, len(ch) / 4)
                if BOWLS:                                                     # a rubbed bowl: slow swell, two partials beating
                    lfo = 0.45 + 0.55 * np.sin(2 * np.pi * rng.uniform(0.04, 0.09) * t + rng.uniform(0, 2 * np.pi)) ** 2
                    b = rng.uniform(0.5, 3.0); f2 = TONE[(n[0], n[1])][min(n[2], 7)] * f / freq(n)
                    out[c, s0:s1] += 1.3 * w * lfo * (0.5 * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.3)) + 0.5 * np.sin(2 * np.pi * (f + b) * t + rng.uniform(0, 6.3))
                                                      + 0.18 * np.sin(2 * np.pi * f2 * t + rng.uniform(0, 6.3)))
                else:
                    lfo = 0.7 + 0.3 * np.sin(2 * np.pi * rng.uniform(0.05, 0.16) * t + rng.uniform(0, 2 * np.pi))
                    out[c, s0:s1] += w * lfo * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
if BOWLS:
    # the drone: the current chord's lowest tone an octave down, gliding (3 s) at each change of chord; continuous, very soft
    CRd = 200; tc = W0 + np.arange(int((W1 - W0) * CRd) + 2) / CRd
    root = np.array([placed(chord_at(x)[1][0])[0] / 2 for x in tc])
    k_ = np.exp(-np.abs(np.arange(-3 * CRd, 3 * CRd + 1)) / (0.8 * CRd)); k_ /= k_.sum()
    f0c = np.exp(np.convolve(np.pad(np.log(root), 3 * CRd, mode='edge'), k_, 'valid'))
    f0 = np.interp(tt, tc, f0c); ph = 2 * np.pi * np.cumsum(f0) / SR + 2 * np.pi * W0 * f0[0]
    on_env = smoothstep((tt - (t_first - 2.5)) / 4.0)
    dr = np.zeros(N)
    for hh, aa, bb in ((1, 1.0, 0.7), (2, 0.45, 1.3), (3, 0.18, 2.1)):
        dr += aa * (np.sin(hh * ph) + 0.6 * np.sin(hh * ph + 2 * np.pi * bb * tt)) / 1.6
    dr += 0.35 * np.sin(ph / 2)                                                # a soft sub-octave
    r_rest = np.sqrt(np.mean(out ** 2))
    for c in (0, 1): out[c] += 0.09 * on_env * dr
    # the overtone chant: a voice on the drone (harmonics 1/h, a broad vowel formant), and a narrow second formant that sweeps slowly
    # from harmonic to harmonic, so single harmonics ring out one by one; the harmonics sung are those within 15 cents of a computed
    # tone (any octave); each held about 3.5 s, gliding 1.2 s; phrases of 11 s with a breath between
    allf = np.array([v for k_t in TONE for v in TONE[k_t]])
    def near(fr): c = 1200 * np.log2(fr / allf); c = (c + 600) % 1200 - 600; return np.min(np.abs(c))
    targets = {}
    for x in sorted(set(root.round(4))):
        hs = [h for h in range(4, 13) if h * x < 3200 and near(h * x) < 15] or [4, 6, 8]
        targets[x] = hs + hs[-2:0:-1]
    log('chant: harmonics sung on each drone: ' + '; '.join(f'{x:.2f} Hz: {sorted(set(v))}' for x, v in targets.items()))
    hold = 3.5; seq_h = np.zeros(len(tc))
    for i, x in enumerate(tc):
        v_ = placed(chord_at(x)[1][0])[0] / 2; L_ = targets[min(targets, key=lambda k: abs(k - v_))]; seq_h[i] = L_[int(x // hold) % len(L_)]
    kg = np.exp(-np.abs(np.arange(-int(1.2 * CRd), int(1.2 * CRd) + 1)) / (0.35 * CRd)); kg /= kg.sum()
    hc = np.exp(np.convolve(np.pad(np.log(seq_h), int(1.2 * CRd), mode='edge'), kg, 'valid'))  # formant centre in harmonics
    ph_t = (tc % 12.5); breath = smoothstep(ph_t / 2.5) * smoothstep((11.0 - ph_t) / 2.5) * (ph_t < 11.0)
    start = body_t0 if body_t0 else t_first
    breath *= smoothstep((tc - start) / 6.0)
    ch_sig = np.zeros(N)
    for hh in range(1, 41):
        fh = hh * f0c
        if fh.min() > 4500: break
        g1 = 1 / (1 + ((fh - 650) / 300) ** 2); g2 = 1 / (1 + ((hh - hc) / 0.16) ** 2)
        amp = hh ** -0.8 * (0.22 * g1 + 2.6 * g2) * breath
        ch_sig += np.interp(tt, tc, amp) * np.sin(hh * ph + 0.3 * hh)
    gl_, gr_ = pan_gains(0.15)
    out[0] += 0.25 * gl_ * ch_sig; out[1] += 0.25 * gr_ * ch_sig
    log(f'levels (RMS against bowls + pulse + bed): drone {20 * np.log10(np.sqrt(np.mean((0.09 * on_env * dr) ** 2)) / r_rest):.1f} dB, '
        f'chant {20 * np.log10(np.sqrt(np.mean((0.25 * ch_sig) ** 2)) / r_rest):.1f} dB')
def reverb(x, rt60=2.8, wet=0.33):
    L = int(rt60 * 1.2 * SR); t = np.arange(L) / SR; y = np.zeros_like(x)
    for c in (0, 1):
        ir = rng.standard_normal(L) * np.exp(-6.9 * t / rt60)
        sos_ = butter(1, 5000, 'low', fs=SR, output='sos'); early = sosfiltfilt(sos_, ir); late = sosfiltfilt(butter(1, 1500, 'low', fs=SR, output='sos'), ir)
        w = np.exp(-t / 0.6); z = w * early + (1 - w) * late                    # darker as it decays
        z[:int(0.018 * SR)] = 0; z /= np.sqrt(np.sum(z ** 2)); y[c] = fftconvolve(x[c], z)[:x.shape[1]]
    return (1 - wet) * x + wet * y * 2.2
mix = reverb(out)
mix = sosfiltfilt(butter(2, [35, 11000], 'bandpass', fs=SR, output='sos'), mix, axis=1)
rms = np.sqrt(np.convolve(np.mean(mix ** 2, 0), np.ones(int(0.4 * SR)) / int(0.4 * SR), 'same'))
thr = 0.35 * rms.max(); g = np.minimum(1, (np.maximum(rms, 1e-9) / thr) ** -(1 - 1 / 2.5))
k = np.exp(-np.abs(np.arange(-SR, SR + 1)) / (0.35 * SR)); g = fftconvolve(g, k / k.sum(), 'same'); mix *= g
if GROUND:
    gm = sosfiltfilt(butter(2, [35, 11000], 'bandpass', fs=SR, output='sos'), reverb(gb_out), axis=1)
    def rms_(a, t0, t1): i, j = int((t0 - W0) * SR), int((t1 - W0) * SR); return np.sqrt(np.mean(a[:, max(0, i):max(0, j)] ** 2)) if j > i else 0
    body = rms_(mix, 20, min(100, W1)); ring = rms_(gm, t_first, t_first + 6)
    if body > 0 and ring > 0: gm *= 10 ** (-3 / 20) * body / ring
    mix += gm
    log(f'ground bowl (symmetry heptahedron, {", ".join(f"{x:.2f}" for x in GB)} Hz, and {GB[0] / 2:.2f} Hz): struck at 0 s, '
        f'{t_first:.2f} s and {"mirrored at " + str(T_END) + " s" if PAL else f"{TC:.2f} s"}; first 6 s of its ring 3 dB under the music body (20-100 s)')
fo = (tt > T_END - 3) & (not PAL); mix[:, fo] *= np.cos(np.clip((tt[fo] - (T_END - 3)) / 3, 0, 1) * np.pi / 2) ** 2
if EXC: a = int(round((EXC[0] - W0) * SR)); mix = mix[:, a:a + int(EXC[1] * SR)]; tt = tt[a:a + int(EXC[1] * SR)]
if PAL and not EXC: mix = np.concatenate([mix, mix[:, ::-1]], 1); tt = np.arange(mix.shape[1]) / SR   # forward, then backwards
mix *= 10 ** (-1 / 20) / np.max(np.abs(mix))
q = np.round(mix * 32767 + rng.triangular(-1, 0, 1, mix.shape)).clip(-32768, 32767).astype(np.int16)
wavfile.write(OUT + '.wav', SR, q.T.copy())
if EXACT and SPARSE:
    dev = max(abs((round((t - ATT_SMALL - W0) * SR) + int(ATT_SMALL * SR)) / SR + W0 - t) for t in SPARSE if W0 <= t < W1)
    log(f'onset check: {sum(1 for t in SPARSE if W0 <= t < W1)} sparse landings in the forward half; attack peak placed within {1000 * dev:.3f} ms of the landing at worst')
    # in the sound itself: each exact strike's own sound (its bowl, as placed): its audible onset = the first time its envelope
    # (Hilbert, 5 ms smoothing, over the first 0.1 s) reaches half its peak, against its landing. (Within the mix a strike cannot be
    # isolated: the earlier bowls are still ringing.)
    from scipy.signal import hilbert
    k_half = {}; dv = []
    for (t0, n, mult, g, p_, rv, li) in notes:
        if li != 100 or not (W0 <= t0 + ATT_SMALL < W1): continue
        key = (n, round(mult, 6))
        if key not in k_half:
            h = bowl(n, mult, False)[:int(0.1 * SR)]; env = np.convolve(np.abs(hilbert(h)), np.ones(240) / 240, 'same')
            k_half[key] = int(np.argmax(env >= 0.5 * env.max()))
        dv.append((round((t0 - W0) * SR) + k_half[key]) / SR + W0 - (t0 + ATT_SMALL))
    if dv: log(f'audio check: {len(dv)} exact strikes; audible onset (half-peak of each bowl envelope) at {1000 * min(dv):+.2f} to {1000 * max(dv):+.2f} ms from the landing (worst {1000 * max(abs(x) for x in dv):.2f} ms)')

# ---------------- listening proxies ----------------
x = q.astype(float) / 32768; m = x.mean(0)
pk = 20 * np.log10(np.max(np.abs(x))); rm = 20 * np.log10(np.sqrt(np.mean(x ** 2))); clip = int(np.sum(np.abs(q.astype(int)) >= 32767))
f, P = welch(m, SR, nperseg=8192); hi = P[f > 4000].sum() / P.sum(); cen = (f * P).sum() / P.sum()
st = np.sqrt(np.mean(x[:, :len(m) // 2400 * 2400].reshape(2, -1, 2400) ** 2, axis=(0, 2)))
prev = np.convolve(st, np.ones(20) / 20, 'full')[19:len(st) - 1]; jump = np.max(st[20:] / np.maximum(prev[:len(st) - 20], 0.01))   # rises out of near silence (< -40 dBFS) not counted
log(f'length {len(m) / SR:.2f} s; peak {pk:.2f} dBFS; RMS {rm:.1f} dBFS; crest {pk - rm:.1f} dB; samples at full scale {clip}; '
    f'energy above 4 kHz {100 * hi:.2f}%; spectral centroid {cen:.0f} Hz; largest 50 ms rise over the previous second {20 * np.log10(jump):.1f} dB')
try:
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    fig, ax = plt.subplots(3, 1, figsize=(11, 9))
    ax[0].semilogx(f[1:], 10 * np.log10(P[1:] / P.max())); ax[0].set_xlim(30, 20000); ax[0].set_ylim(-90, 2)
    ax[0].set_xlabel('Hz'); ax[0].set_ylabel('dB'); ax[0].set_title('long-term spectrum (mono)')
    ax[1].specgram(m, NFFT=4096, Fs=SR, noverlap=2048, cmap='magma', vmin=-140, xextent=(tt[0], tt[-1])); ax[1].set_ylim(0, 5000); ax[1].set_ylabel('Hz'); ax[1].set_title('spectrogram')
    ts = tt[0] + np.arange(len(st)) * 0.05; ax[2].plot(ts, 20 * np.log10(st + 1e-9), lw=0.7); ax[2].set_ylim(-60, 0); ax[2].set_xlabel('film seconds'); ax[2].set_ylabel('dBFS (50 ms RMS)')
    for a_, b_ in TURNS: ax[2].axvspan(a_, b_, color='0.85', zorder=0)
    ax[2].set_title('loudness over time (grey: turns)'); fig.tight_layout(); fig.savefig(OUT + '-check.png', dpi=80)
except ImportError: pass
ok = clip == 0 and -1.2 < pk <= -0.9 and hi < 0.05
open(OUT + '.log', 'w').write('\n'.join(LOG) + '\n')
print('FINAL ok' if ok else 'FINAL FAIL')
