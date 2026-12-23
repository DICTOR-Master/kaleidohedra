# The Platonic heptahedra film's score: singing bowls fitted to the film's own event timeline, in the manner of the Penta-die film's
# approved score (studies/2026-12-06-penta-die-music, scripts/score.py with --bowls --palindrome --ground --exact; README sections
# 5-7), from which the sound engine (bowls, rubbed bowls on the held chord, drone, overtone chant, reverb, levelling, the exact strikes
# where landings are sparse, the palindrome) is taken unchanged. With Claude (Anthropic).
# ORIGINAL: no melody, motif, progression or arrangement of any existing work is quoted or imitated; every pitch is a computed tone
# (times a power of two): the Neumann tones of the film's five heptahedra (scripts/tones.py, film size, n = 24).
#
# What is new here (the film is not the Penta-die film): five solids in turn, each with its own tones.
# - Pitch. Tone k of solid X's piece (k = 1..8) = ANCHOR x sqrt(lambda_k(X) / lambda_1(D)) at film size (every solid circumradius 1, so
#   the big tetrahedron pieces sound lowest); ANCHOR = 220 Hz (the dodecahedron piece's lowest tone), as the Penta-die score's R.
# - Harmony (the Penta-die rule: just-interval cost, no two notes within 70 c; a repeated tone counted once). The dodecahedron's chord =
#   the most consonant three of its own six lowest tones; as each further solid comes forward one note changes (two kept) to one of
#   that solid's tones, chosen among the tones of the solids present (as the Penta-die chord changed one note as each kind entered);
#   drone and bed glide; a deep bowl of the entering note on the solid's first landing. The close (all five resting in their places):
#   the most consonant five-note chord holding one tone of each solid, struck and rolled.
# - Landings. Where sparse (gap to the nearer landing over 0.10 s, whole above 0.20 s, and each shell's opening), every piece strikes
#   its own bowl exactly at its landing (its solid's tones, tone 1 brought out, in the octave of its shell's line); where dense, the
#   Penta-die pulse: per solid one line per shell (core, shell 1, shell 2), on a 0.25 s pulse, sounding when pieces land in the beat,
#   figures growing as the shell fills, repeating softer while nothing lands, older lines softer as a newer one enters.
# - Terms. As each term appears on the strip (data/events.json terms times), a large bowl of that solid struck on one of its own
#   tones: the three of its tones (not in the chord, 70 c apart) most consonant with its chord, core term the lowest, shell 1 the
#   middle, shell 2 the highest, so each solid's three terms rise; the fifteen pitches checked distinct.
# - The ground bowl (in place of the Penta-die's symmetry heptahedron): the five pieces' lowest tones together, the lowest also an
#   octave down; struck at 0 s and at the first landing, and time-reversed into the turn (the end of the forward film: 181 s, 201 s on whole shells), so the mirror rings it after the turn.
# - The loop: the forward score, then the same sound reversed in time (the music study's choice for the Penta-die loop); the film's
#   frame mirror (loop frame 2N-1-f) and the audio mirror (2 T_END - t) put every event in the same frame.
# Usage: score.py TONES.json EVENTS.json OUT_PREFIX
import sys, json, itertools, zlib, numpy as np
from scipy.signal import fftconvolve, butter, sosfiltfilt, welch, hilbert
from scipy.io import wavfile
SR, ANCHOR, PULSE = 48000, 220.0, 0.25
ATT_SMALL, ATT_BIG = 0.010, 0.025
tones_path, ev_path, OUT = sys.argv[1:4]
T = json.load(open(tones_path))['shapes']; E = json.load(open(ev_path))
T_END, P, ORDER = float(E['tEnd']), E['passages'], 'DICTO'
TERMS = E['terms']['solids']
rng = np.random.default_rng(20261220)
l1 = T['D']['lambda_true'][1]
TONE = {K: ANCHOR * np.sqrt(np.array(T[K]['lambda_true'][1:9]) / l1) for K in ORDER}
PAN = {K: -0.4 + 0.2 * i for i, K in enumerate(ORDER)}                         # each solid's place in the line-up, left to right
LOG = []
def log(s): print(s, flush=True); LOG.append(s)
log('tones (Hz, film size): ' + '; '.join(f'{K} ' + ', '.join(f'{f:.2f}' for f in TONE[K]) for K in ORDER))

# ---------------- harmony (the Penta-die rule) ----------------
JUST = [(0, 0), (1200, 0), (701.955, 2), (498.045, 2), (386.314, 4), (813.686, 4), (315.641, 5), (884.359, 5)]
def icost(c):
    c = c % 1200; d = min(abs(c - j) + w for j, w in JUST + [(1200 + 0, 0)])
    return d + (80 if 8 < c < 120 or 1080 < c < 1192 else 0)
NOTES = [(K, k) for K in ORDER for k in range(1, 9)]
def freq(n): return TONE[n[0]][n[1] - 1]
def placed(n, lo=ANCHOR * 0.75):
    f = freq(n); j = 0
    while f * 2.0 ** j >= 2 * lo: j -= 1
    while f * 2.0 ** j < lo: j += 1
    return f * 2.0 ** j, j
CENTS = {n: 1200 * np.log2(placed(n)[0] / ANCHOR) for n in NOTES}
RAW = {n: 1200 * np.log2(freq(n) / ANCHOR) for n in NOTES}
# a repeated tone (the 3-fold pieces I, T, O have pairs; within 10 c) counts once: the first of each repeated group is kept
UNIQ = {K: [] for K in ORDER}
for K in ORDER:
    for k in range(1, 9):
        if all(abs(RAW[(K, k)] - RAW[(K, j)]) > 10 for j in UNIQ[K]): UNIQ[K].append(k)
log('distinct tones per piece (repeats within 10 c counted once): ' + ', '.join(f'{K} {UNIQ[K]}' for K in ORDER))
def fold(a, b): d = abs(CENTS[a] - CENTS[b]) % 1200; return min(d, 1200 - d)
def chord_cost(ch):
    pc = [icost(CENTS[a] - CENTS[b]) for a, b in itertools.combinations(ch, 2)]; return np.mean(pc) + 0.5 * np.max(pc)
def gap_ok(ch): return all(fold(a, b) >= 70 for a, b in itertools.combinations(ch, 2))
def best(pool, size, prev=(), common=0, must=None):
    """the Penta-die rule: the most consonant `size` notes of pool, keeping exactly `common` notes of prev, holding a note of the
    `must` solid; no two notes within 70 c (octaves folded)"""
    c = [x for x in itertools.combinations(pool, size) if gap_ok(x) and (not prev or len(set(x) & set(prev)) == common)
         and (must is None or any(n[0] == must for n in x))]
    return tuple(sorted(min(c, key=chord_cost), key=lambda n: CENTS[n]))
def describe(ch):
    root = CENTS[ch[0]]; parts = [f"cost {chord_cost(ch):.1f}:"]
    for n in ch:
        c = (CENTS[n] - root) % 1200; j = min(JUST, key=lambda x: abs(c - x[0]))
        parts.append(f"{n[0]} tone {n[1]} ({placed(n)[0]:.2f} Hz, {c:.1f} c; just {j[0]:.0f} {c - j[0]:+.1f})")
    return ', '.join(parts)
# the harmony moves as in the Penta-die score: the first solid's chord from its own six lowest tones; as each further solid comes
# forward one note changes (two kept), the new note one of the entering solid's tones; pool = the solids present so far
CH, ENTER, present, prev = {}, {}, [], ()
for K in ORDER:
    present.append(K); pool = [(X, k) for X in present for k in UNIQ[X][:6]]
    CH[K] = best(pool, 3) if not prev else best(pool, 3, prev=prev, common=2, must=K)
    ENTER[K] = next(n for n in CH[K] if n[0] == K) if prev else CH[K][0]; prev = CH[K]
    log(f'{K} comes forward: chord {describe(CH[K])}; its note {K} tone {ENTER[K][1]}')
# the close (all five resting in their places): the most consonant five notes holding one tone of each solid
FULL = tuple(sorted(min((x for x in itertools.product(*[[(K, k) for k in UNIQ[K][:6]] for K in ORDER]) if gap_ok(x)), key=chord_cost), key=lambda n: CENTS[n]))
log(f'close (all five resting), one tone of each solid: {describe(FULL)}')
# the term bowls: for each solid, three of its own tones (not in its chord, 70 c apart) most consonant with its chord, rising
TB = {}
for K in ORDER:
    cand = [(K, k) for k in UNIQ[K] if all(fold((K, k), n) >= 10 for n in CH[K])]
    trio = min((x for x in itertools.combinations(cand, 3) if gap_ok(x)), key=lambda x: sum(chord_cost(CH[K] + (n,)) for n in x))
    TB[K] = sorted(trio, key=lambda n: placed(n)[0])

# ---------------- the film's moments ----------------
LAND = sorted(((e['t'], e['solid'], e['shell']) for e in E['events']), key=lambda x: x[0])
ET = np.array([x[0] for x in LAND])
t_first = ET[0]
first = {(K, s): min(x[0] for x in LAND if x[1] == K and x[2] == s) for K in ORDER for s in range(3)}
TC = P['O']['back'][1]                                                          # the last solid in its place: the close
changes = [(P[K]['fwd'][0], CH[K]) for K in ORDER] + [(TC, FULL)]
TURNS = [(P[K]['shell2'][1], P[K]['back'][0]) for K in ORDER]                   # each finished solid held before it goes back
def chord_at(t):
    c = changes[0]
    for x in changes:
        if x[0] <= t + 1e-9: c = x
    return c
log(f'landings {len(LAND)} from {t_first:.2f} s to {ET[-1]:.2f} s; chord changes at ' + ', '.join(f'{t:.1f}' for t, _ in changes) + f' s; turn at {T_END:.1f} s')

# ---------------- the process: lines, beats, figures (the Penta-die pulse, per solid) ----------------
SHELL_LINE = [(0.0, 1, 'up', 6, -0.15, 1.00), (0.5, 2, 'updown', 6, 0.3, 0.65), (0.0, 2, 'down', 5, -0.3, 0.55)]   # off, octave, figure, Lmax, pan, level
LEVEL_EXACT = [1.0, 0.8, 0.7]
def figure(kind, chord, L):
    N = [(n, 0) for n in chord] + [(n, 1) for n in chord]
    up = N[:L]
    if kind == 'up': return up
    if kind == 'down': return up[::-1]
    return up + up[-2:0:-1] if L > 2 else up
notes = []                                                                     # (time, note, octave multiplier, gain, pan, reversed, line)
for si, K in enumerate(ORDER):
    t_core, t_leave = first[(K, 0)], P[K]['back'][0]
    def tau_free(t): return 2.5 * np.clip((t - t_core) / 8, 0, 1) if t_core <= t < t_leave else 0.0
    for s, (off, octv, fig, Lmax, pan1, lev) in enumerate(SHELL_LINE):
        t_on = first[(K, s)]; tot = sum(1 for x in LAND if x[1] == K and x[2] == s)
        count, idx, L, last_t = 0, 0, 1, -1e9
        b = int(np.floor(t_on / PULSE - off)) - 1
        while True:
            b += 1; t = (b + off) * PULSE
            if t >= t_leave: break
            i0, i1 = np.searchsorted(ET, t - PULSE, 'right'), np.searchsorted(ET, t, 'right')
            E_b = [x for x in LAND[i0:i1] if x[1] == K and x[0] >= t_on - 1e-9]
            count += sum(1 for x in E_b if x[2] == s)
            target = 1 + int(round((Lmax - 1) * (count / tot) ** 0.7))
            newer = sum(1 for s2 in range(s + 1, 3) if first[(K, s2)] <= t)
            g_line = lev * (0.6 if newer else 1.0)
            if E_b:
                act = min(1.0, 0.55 + 0.2 * np.log10(len(E_b))); last_t = t
            else:
                tf = tau_free(t)
                if tf <= 0: continue
                act = 0.7 * np.exp(-(t - last_t) / tf)
                if act < 0.06: continue
            chord = CH[K]
            F = figure(fig, chord, min(L, 2 * len(chord)))
            if idx % len(F) == 0: L = target
            F = figure(fig, chord, min(L, 2 * len(chord)))
            n, xo = F[idx % len(F)]
            notes.append((t, n, 2.0 ** (placed(n)[1] + xo) * octv, g_line * act * 0.45, float(np.clip(PAN[K] + pan1, -0.8, 0.8)), False, 10 * si + s))
            idx += 1
    nE = ENTER[K]                                                              # the deep bowl on the solid's first landing: its note
    notes.append((t_core - ATT_BIG, nE, 2.0 ** (placed(nE)[1] - 1), 0.7, PAN[K], False, -1))
for j, n in enumerate(FULL):                                                   # the close: the fullest chord, rolled gently
    for o, g in ((0, 0.6), (-1, 0.45)): notes.append((TC + 0.07 * j, n, 2.0 ** (placed(n)[1] + o), g, 0.6 * np.sin(2.4 * j), False, -2))
# the terms: a large bowl as each term appears, on the solid's term tone s (core lowest, shell 1 middle, shell 2 top): they rise
TERM_NOTES = []
for K in ORDER:
    for s, tt_ in enumerate(P[K]['terms']):
        n = TB[K][s]; m = 2.0 ** placed(n)[1]
        notes.append((tt_ - ATT_BIG, n, m, 0.75, PAN[K], False, -3)); TERM_NOTES.append((tt_, K, s, TERMS[K]['terms'][s], n, freq(n) * m))
log('term bowls: ' + '; '.join(f'{K} {v} at {t:.2f} s: {K} tone {n[1]} {f:.2f} Hz' for t, K, s, v, n, f in TERM_NOTES))
fq = [x[5] for x in TERM_NOTES]; dmin = min(abs(1200 * np.log2(a / b)) for a, b in itertools.combinations(fq, 2))
TERMS_DISTINCT = dmin > 10
log(f'the fifteen term pitches: closest two {dmin:.1f} c apart (distinct: {TERMS_DISTINCT})')
# sparse weights and the exact strikes (the Penta-die --exact rule)
lt = ET; gap = np.minimum(np.diff(lt, prepend=-np.inf), np.diff(lt, append=np.inf))
u_ = np.clip((gap - 0.10) / 0.10, 0, 1); wsp = u_ * u_ * (3 - 2 * u_)
for K in ORDER:
    for s in range(3):
        ix = [i for i, x in enumerate(LAND) if x[1] == K and x[2] == s]
        for j, i in enumerate(ix[:6]):
            if j > 0 and lt[i] - lt[ix[j - 1]] <= 0.03: break
            wsp[i] = 1.0
def S_at(t): i = int(np.clip(np.searchsorted(lt, t), 1, len(lt) - 1)); return wsp[i - 1] if t - lt[i - 1] < lt[i] - t else wsp[i]
notes = [(t, n, m, g * (1 - S_at(t)) if 0 <= li < 100 else g, p, rv, li) for (t, n, m, g, p, rv, li) in notes]
notes = [x for x in notes if x[3] > 1e-3]
SPARSE = []
for (t, K, s), w in zip(LAND, wsp):
    if w < 0.01: continue
    notes.append((t - ATT_SMALL, (K, 1), float(SHELL_LINE[s][1]), 0.9 * LEVEL_EXACT[s] * w, float(np.clip(PAN[K] + SHELL_LINE[s][4], -0.8, 0.8)), False, 100))
    SPARSE.append(t)
log(f'exact strikes: {len(SPARSE)} of {len(LAND)} landings (sparse, or a shell opening); per solid ' + ', '.join(f'{K} {sum(1 for (t, k, s), w in zip(LAND, wsp) if k == K and w >= 0.01)}' for K in ORDER))
log(f'notes: {len(notes)}; pulse notes {sum(1 for x in notes if 0 <= x[6] < 100)}')

# ---------------- sound (the Penta-die engine) ----------------
N = int(round(T_END * SR)); tt = np.arange(N) / SR; out = np.zeros((2, N))
def pan_gains(p): p = np.clip(p, -0.85, 0.85); return np.cos((p + 1) * np.pi / 4), np.sin((p + 1) * np.pi / 4)
_tpl = {}
def bowl(n, mult, big):
    key = ('bowl', n, round(mult, 6), big)
    if key in _tpl: return _tpl[key]
    r = np.random.default_rng(zlib.crc32(repr(key).encode()))
    f = TONE[n[0]] * mult; fk = f[n[1] - 1]
    tau1 = float(np.clip(16.0 * (fk / 220) ** -0.35, 8, 24)) if big else float(np.clip(5.0 * (fk / 220) ** -0.4, 2.5, 7))
    L = int(min(4 * tau1, 40 if big else 16) * SR); t = np.arange(L) / SR; h = np.zeros(L)
    for j, fj in enumerate(f):
        if fj > 8000 or fj < 30: continue
        a = (1.0 if j == n[1] - 1 else 0.3 * (j + 1) ** -0.5) / (1 + (fj / 3000) ** 2); tau = tau1 * (fk / fj) ** 0.6
        b = r.uniform(0.5, 3.0)
        h += a * 0.5 * (np.sin(2 * np.pi * fj * t) + np.sin(2 * np.pi * (fj + b) * t)) * np.exp(-t / tau)
    att = int((ATT_BIG if big else ATT_SMALL) * SR); h[:att] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(att) / att)
    h[-int(0.5 * SR):] *= np.linspace(1, 0, int(0.5 * SR)); h /= np.max(np.abs(h)); _tpl[key] = h; return h
groups = {}
for (t, n, mult, g, p, rv, li) in notes:
    gl, gr = pan_gains(p); d = groups.setdefault((n, round(mult, 6), li < 0, li == 100), [[], [], []]); d[0].append(t); d[1].append(g * gl); d[2].append(g * gr)
for (n, mult, big, exact), (ts, gl, gr) in groups.items():
    h = bowl(n, mult, big); idx = np.round(np.array(ts) * SR).astype(int)
    lo = max(0, -idx.min()); n_ = N + len(h) + lo; tr = np.zeros((2, n_)); ok_ = idx + lo < n_
    np.add.at(tr[0], idx[ok_] + lo, np.array(gl)[ok_]); np.add.at(tr[1], idx[ok_] + lo, np.array(gr)[ok_])
    for c in (0, 1): out[c] += fftconvolve(tr[c], h)[lo:lo + N]
# the ground bowl: the five pieces' lowest tones together (and the lowest an octave down), in phase as cosines (mirror-safe)
GB = np.sort([TONE[K][0] for K in ORDER]); rg = np.random.default_rng(7)
Lg = int(70 * SR); tg = np.arange(Lg) / SR; hg = np.zeros((2, Lg))
parts = [(GB[0] / 2, 0.7, 30.0)] + [(f, 1.0 / (1 + (f / 3000) ** 2), 26.0 * (GB[0] / f) ** 0.5) for f in GB]
for f, a, tau in parts:
    for c in (0, 1):
        b = rg.uniform(0.5, 3.0); hg[c] += a * 0.5 * (np.cos(2 * np.pi * f * tg) + np.cos(2 * np.pi * (f + b) * tg)) * np.exp(-tg / tau)
hg[:, -int(4 * SR):] *= np.linspace(1, 0, int(4 * SR)); hg /= np.max(np.abs(hg))
ramp = np.ones(Lg); ra = int(0.03 * SR); ramp[:ra] = 0.5 - 0.5 * np.cos(np.pi * np.arange(ra) / ra)
gb_out = np.zeros_like(out)
def place(sig, t_start, g):
    i0 = int(round(t_start * SR)); a_, b_ = max(0, i0), min(N, i0 + sig.shape[1])
    if a_ < b_: gb_out[:, a_:b_] += g * sig[:, a_ - i0:b_ - i0]
place(hg, 0.0, 0.6); place(hg * ramp, t_first - 0.03, 1.0); place(hg[:, ::-1], T_END - (Lg - 1) / SR, 1.0)
# the bed: the current chord sustained as rubbed bowls, crossfading at each change; fuller while each finished solid is held
def smoothstep(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)
turn_env = np.zeros(N)
for a, b in TURNS: turn_env = np.maximum(turn_env, smoothstep((tt - a + 0.5) / 2) * smoothstep((b + 0.5 - tt) / 2.5))
bed_level = 0.05 * smoothstep((tt - t_first) / 6) * (1 + 1.2 * turn_env)
bed_level *= np.where(tt >= TC, 1.0 + 1.0 * smoothstep((tt - TC) / 3), 1.0)
for i, (t0, ch) in enumerate(changes):
    t1 = changes[i + 1][0] if i + 1 < len(changes) else T_END + 5
    env = smoothstep((tt - t0 + 1.0) / 2.0) * smoothstep((t1 + 1.0 - tt) / 2.0) * bed_level
    on = np.nonzero(env > 1e-6)[0]
    if not len(on): continue
    s0, s1 = on[0], on[-1] + 1; t = tt[s0:s1]
    for n in ch:
        for o, g in ((-1, 0.8), (0, 0.45)):
            f = placed(n)[0] * 2.0 ** o
            for c in (0, 1):
                w = g * env[s0:s1] / max(1, len(ch) / 4)
                lfo = 0.45 + 0.55 * np.sin(2 * np.pi * rng.uniform(0.04, 0.09) * t + rng.uniform(0, 2 * np.pi)) ** 2
                b = rng.uniform(0.5, 3.0); f2 = TONE[n[0]][min(n[1], 7)] * f / freq(n)
                out[c, s0:s1] += 1.3 * w * lfo * (0.5 * np.sin(2 * np.pi * f * t + rng.uniform(0, 6.3)) + 0.5 * np.sin(2 * np.pi * (f + b) * t + rng.uniform(0, 6.3))
                                                  + 0.18 * np.sin(2 * np.pi * f2 * t + rng.uniform(0, 6.3)))
# the drone: the current chord's lowest note an octave down, gliding (3 s) at each change; continuous, very soft
CRd = 200; tc = np.arange(int(T_END * CRd) + 2) / CRd
root = np.array([placed(chord_at(x)[1][0])[0] / 2 for x in tc])
k_ = np.exp(-np.abs(np.arange(-3 * CRd, 3 * CRd + 1)) / (0.8 * CRd)); k_ /= k_.sum()
f0c = np.exp(np.convolve(np.pad(np.log(root), 3 * CRd, mode='edge'), k_, 'valid'))
f0 = np.interp(tt, tc, f0c); ph = 2 * np.pi * np.cumsum(f0) / SR
on_env = smoothstep((tt - (t_first - 2.5)) / 4.0)
dr = np.zeros(N)
for hh, aa, bb in ((1, 1.0, 0.7), (2, 0.45, 1.3), (3, 0.18, 2.1)):
    dr += aa * (np.sin(hh * ph) + 0.6 * np.sin(hh * ph + 2 * np.pi * bb * tt)) / 1.6
dr += 0.35 * np.sin(ph / 2)
r_rest = np.sqrt(np.mean(out ** 2))
for c in (0, 1): out[c] += 0.09 * on_env * dr
# the overtone chant on the drone: only harmonics within 15 cents of a computed tone
allf = np.array([v for K in TONE for v in TONE[K]])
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
hc = np.exp(np.convolve(np.pad(np.log(seq_h), int(1.2 * CRd), mode='edge'), kg, 'valid'))
ph_t = (tc % 12.5); breath = smoothstep(ph_t / 2.5) * smoothstep((11.0 - ph_t) / 2.5) * (ph_t < 11.0)
breath *= smoothstep((tc - t_first) / 6.0)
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
        early = sosfiltfilt(butter(1, 5000, 'low', fs=SR, output='sos'), ir); late = sosfiltfilt(butter(1, 1500, 'low', fs=SR, output='sos'), ir)
        w = np.exp(-t / 0.6); z = w * early + (1 - w) * late
        z[:int(0.018 * SR)] = 0; z /= np.sqrt(np.sum(z ** 2)); y[c] = fftconvolve(x[c], z)[:x.shape[1]]
    return (1 - wet) * x + wet * y * 2.2
mix = reverb(out)
mix = sosfiltfilt(butter(2, [35, 11000], 'bandpass', fs=SR, output='sos'), mix, axis=1)
rms = np.sqrt(np.convolve(np.mean(mix ** 2, 0), np.ones(int(0.4 * SR)) / int(0.4 * SR), 'same'))
thr = 0.35 * rms.max(); g = np.minimum(1, (np.maximum(rms, 1e-9) / thr) ** -(1 - 1 / 2.5))
k = np.exp(-np.abs(np.arange(-SR, SR + 1)) / (0.35 * SR)); g = fftconvolve(g, k / k.sum(), 'same'); mix *= g
gm = sosfiltfilt(butter(2, [35, 11000], 'bandpass', fs=SR, output='sos'), reverb(gb_out), axis=1)
def rms_(a, t0, t1): i, j = int(t0 * SR), int(t1 * SR); return np.sqrt(np.mean(a[:, i:j] ** 2))
body = rms_(mix, 20, TC - 4); ring = rms_(gm, t_first, t_first + 6)   # music body: 20 s to just before the close (whole-shell film 23 Dec; was 20-170 s)
gm *= 10 ** (-3 / 20) * body / ring; mix += gm
log(f'ground bowl (the five pieces\' lowest tones {", ".join(f"{x:.2f}" for x in GB)} Hz, and {GB[0] / 2:.2f} Hz): struck at 0 s, '
    f'{t_first:.2f} s and mirrored at {T_END:.0f} s; first 6 s of its ring 3 dB under the music body (20-{TC - 4:.0f} s)')
mix = np.concatenate([mix, mix[:, ::-1]], 1); tt = np.arange(mix.shape[1]) / SR     # forward, then backwards
mix *= 10 ** (-1 / 20) / np.max(np.abs(mix))
q = np.round(mix * 32767 + rng.triangular(-1, 0, 1, mix.shape)).clip(-32768, 32767).astype(np.int16)
wavfile.write(OUT + '.wav', SR, q.T.copy())
# onset checks (as the Penta-die score's): attack peak on the landing; each strike's own audible onset
dev = max(abs((round((t - ATT_SMALL) * SR) + int(ATT_SMALL * SR)) / SR - t) for t in SPARSE)
log(f'onset check: {len(SPARSE)} exact strikes in the forward half; attack peak placed within {1000 * dev:.3f} ms of the landing at worst')
k_half = {}; dv = []
for (t0, n, mult, g_, p_, rv, li) in notes:
    if li != 100: continue
    key = (n, round(mult, 6))
    if key not in k_half:
        h = bowl(n, mult, False)[:int(0.1 * SR)]; env = np.convolve(np.abs(hilbert(h)), np.ones(240) / 240, 'same')
        k_half[key] = int(np.argmax(env >= 0.5 * env.max()))
    dv.append((round(t0 * SR) + k_half[key]) / SR - (t0 + ATT_SMALL))
log(f'audio check: {len(dv)} exact strikes; audible onset (half-peak of each bowl envelope) at {1000 * min(dv):+.2f} to {1000 * max(dv):+.2f} ms from the landing (worst {1000 * max(abs(x) for x in dv):.2f} ms)')
# listening proxies and the loop
x = q.astype(float) / 32768; m = x.mean(0)
pk = 20 * np.log10(np.max(np.abs(x))); rm = 20 * np.log10(np.sqrt(np.mean(x ** 2))); clip = int(np.sum(np.abs(q.astype(int)) >= 32767))
f, Pw = welch(m, SR, nperseg=8192); hi = Pw[f > 4000].sum() / Pw.sum(); cen = (f * Pw).sum() / Pw.sum()
st = np.sqrt(np.mean(x[:, :len(m) // 2400 * 2400].reshape(2, -1, 2400) ** 2, axis=(0, 2)))
half = q.shape[1] // 2; mirror_ok = np.max(np.abs(mix[:, :half] - mix[:, ::-1][:, :half])) < 1e-12
jt = np.max(np.abs(np.diff(mix[:, half - 2:half + 2], axis=1))); j99 = np.percentile(np.abs(np.diff(mix[:, :half], axis=1)), 99.99)
log(f'length {len(m) / SR:.2f} s; peak {pk:.2f} dBFS; RMS {rm:.1f} dBFS; crest {pk - rm:.1f} dB; samples at full scale {clip}; '
    f'energy above 4 kHz {100 * hi:.2f}%; spectral centroid {cen:.0f} Hz')
log(f'palindrome: second half = first half reversed: {mirror_ok}; largest sample step at the turn {jt:.4f} (99.99th percentile {j99:.4f}); '
    f'50 ms RMS by passage (forward): ' + ', '.join(f'{K} {20 * np.log10(np.sqrt(np.mean(st[int(P[K]["fwd"][0] / 0.05):int(P[K]["back"][1] / 0.05)] ** 2)) + 1e-12):.1f} dBFS' for K in ORDER))
try:
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    fig, ax = plt.subplots(2, 1, figsize=(12, 7))
    ax[0].specgram(m, NFFT=4096, Fs=SR, noverlap=2048, cmap='magma', vmin=-140); ax[0].set_ylim(0, 3000); ax[0].set_ylabel('Hz'); ax[0].set_title('spectrogram (the loop)')
    ts = np.arange(len(st)) * 0.05; ax[1].plot(ts, 20 * np.log10(st + 1e-9), lw=0.6); ax[1].set_ylim(-60, 0); ax[1].set_xlabel('loop seconds'); ax[1].set_ylabel('dBFS (50 ms RMS)')
    for t_, K, s, v, n, fr in TERM_NOTES:
        for tx in (t_, 2 * T_END - t_): ax[1].axvline(tx, color='0.7', lw=0.5)
    ax[1].set_title('loudness (grey lines: term bowls, forward and mirrored)'); fig.tight_layout(); fig.savefig(OUT + '-check.png', dpi=80)
except ImportError: pass
ok = clip == 0 and -1.2 < pk <= -0.9 and hi < 0.05 and abs(len(m) / SR - 2 * T_END) < 1e-6 and mirror_ok and TERMS_DISTINCT and max(abs(x) for x in dv) < 0.010
open(OUT + '.log', 'w').write('\n'.join(LOG) + '\n')
print('FINAL ok' if ok else 'FINAL FAIL')
