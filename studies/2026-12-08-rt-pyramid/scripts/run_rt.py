#!/usr/bin/env python3
# DICTO · dictospheres.com — Gap B driver (watched job rt-e2e17). With Claude (Anthropic). Exact (rt_e2e.py).
# Controls (must PASS): cube pyramids C6 (one frame, and five frames: plus the half-turns about the four 3-fold axes) and RD pyramids stay
# ALIVE to 60 pieces (they tile space); the seed of the 17-frame RT search is offered pieces from frames other than class O (the swapped-end
# neighbours are really generated). Control (must FAIL to find a tiling): RT class O DIES (reproduces Result 1 of study
# 2026-11-21-rt-pyramids-sat by independent code).
# Experiment: RT, 17 frames; seeds: one class-O piece (all 30 are equivalent under I_h, which permutes the 17 frames), and all 30 pieces of
# frame 1 (half-turn about one 5-fold axis) and of frame 7 (half-turn about one 3-fold axis): every frame of the set is conjugate under I_h
# to frame 0, 1 or 7, so if all 61 runs die, no edge-to-edge tiling of space has every piece in these 17 frames.
import sys, os, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rt_e2e as R
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'); os.makedirs(d, exist_ok=True)
log = lambda s: print(s, flush=True)
MAXP, MAXN = int(sys.argv[1]), int(sys.argv[2]); only = sys.argv[3] if len(sys.argv) > 3 else 'all'
out = {}
ctl = []
for kind, fr, exp in (('C6', 'O', 'alive'), ('C6', '5', 'alive'), ('RD', 'O', 'alive'), ('RT', 'O', 'dies')):
    r = R.run(kind, fr, 0, 60 if exp == 'alive' else MAXP, MAXN, log=lambda s: None); ctl.append(r['verdict'] == exp)
    log(f'control {kind} frames {fr}: {r["verdict"]} (expected {exp}); nodes {r["nodes"]}, deepest {r["deepest_patch"]}'); out[f'control-{kind}-{fr}'] = r
seeds = [0] + ([30 + s for s in range(30)] + [7 * 30 + s for s in range(30)] if only == 'all' else [])
verd = {}
for k, s in enumerate(seeds):
    r = R.run('RT', '17', s, MAXP, MAXN, log=lambda s: None); verd[s] = r['verdict']; out[f'RT-17-seed{s}'] = r
    log(f'PROGRESS {(k + 1) / len(seeds):.3f} RT 17 frames seed {s} (frame {s // 30}, piece {s % 30}): {r["verdict"]}; nodes {r["nodes"]}, '
        f'deepest {r["deepest_patch"]}, {r["seconds"]} s; frames offered next to the seed {r["seed_neighbour_frames"]}')
swapped = len(out['RT-17-seed0']['seed_neighbour_frames']) > 1
log(f'swapped-end neighbours generated at the class-O seed (frames offered {out["RT-17-seed0"]["seed_neighbour_frames"]}): {swapped}')
json.dump(out, open(os.path.join(d, f'rt-e2e17-{only}-{MAXP}-{MAXN}.json'), 'w'))
vs = sorted(set(verd.values()))
log(f'RT 17 frames: {len(seeds)} seeds, verdicts {[(v, list(verd.values()).count(v)) for v in vs]}')
if vs == ['dies']: log('OUTCOME: every branch dies from every seed: no edge-to-edge tiling of space by RT centre pyramids with every piece in the 17 frames')
elif 'alive' in vs: log('OUTCOME: some search reached the piece cap (alive): see data for the patch')
else: log('OUTCOME: some searches capped (no verdict)')
ok = all(ctl) and swapped and 'capped' not in vs
print('FINAL ok' if ok else 'FINAL FAIL')
