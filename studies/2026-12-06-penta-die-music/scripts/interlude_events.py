# A standalone interlude (DICTO 6 Dec: something to listen to while the film renders): the same self-composing score, driven not by
# the film but by a short imagined growth of the Penta-die: the first R, its ring, the body (all four kinds, accelerating), a turn,
# the flips, shell 1, a turn, part of shell 2, and the close. Kinds in the Penta-die's proportions (R 60, S 60, A 120, B 120).
# Writes an events file in export_schedule.mjs's format. Usage: interlude_events.py OUT.json
import sys, json, numpy as np
rng = np.random.default_rng(126)
KINDS = ['R', 'S', 'A', 'B', 'A_TWIN', 'B_TWIN']; W = np.array([60, 60, 60, 60, 60, 60]) / 360
ev = []
def add(t, role, passage, shell): ev.append([round(float(t), 5), int(rng.choice(6, p=W)) if passage > 1 else 0, role, passage, shell, 0, round(float(rng.uniform(-0.8, 0.8)), 4), 0.0, 1.0])
add(3.0, 0, 0, 0)
for i in range(4): add(4.4 + 0.6 * i, 0, 1, 0)
for i in range(355): add(7.5 + 16.5 * np.sqrt((i + 1) / 355), 0, 2, 0)
for i in range(360): add(28.5 + 6.0 * (i / 359) ** 0.8, 1, 3, 0)
for i in range(1080): t = 35.5 + 12.5 * (i / 1079) ** 0.9; add(t, 0, 4, 1); add(t + 0.35, 1, 4, 1)
for i in range(1400): t = 54.0 + 9.0 * (i / 1399) ** 0.9; add(t, 0, 5, 2); add(t + 0.35, 1, 5, 2)
ev.sort(key=lambda e: e[0])
json.dump({'film': 'interlude (no film)', 'T_END': 82, 'FPS': 30, 'shellFlips': True, 'REV': {'t0': 1000, 'back': 0, 'hold': 0, 'fwd': 0, 'speed': 1},
           'passages': {}, 'turns': [[24.5, 28.0], [48.5, 53.5], [65.0, 82]], 'kinds': KINDS, 'events': ev}, open(sys.argv[1], 'w'))
print(f'{len(ev)} events, close at 65 s, end 82 s')
