"""Part VII (30 Dec 2026): Goldberg's THIRD views of Fig. 7's 12-VI and 12-VI-0 are pictorial views from another direction, not side
elevations (README "OLD SIX ROWS UNDER THE FIXED RULE"). Scored here as what they are: a parallel (orthographic) projection from its
own viewing direction. Viewing direction is pose, not a quantity of the solid; no quantity of any solid is added or changed.
Two stages, the same for every own model and every control:
  ns    the top and front views alone (drawing and model blanked right of the front view), as p7_rescore_old6.py's *ns rows: the
        solid's own quantities and the plan / front pose (rotation, front tilt, scale, offsets) are read from these two views.
        12-VI and 12-VI-0 (vins, vi0ns, RDhexns) were run on 30 Dec by p7_rescore_old6.py; this file runs the same stage for the
        fair-play neighbours 12-V (trap; control para = 12-VII) and 12-VII (para; control trap = 12-V) with the same row loop.
  pict  shape and plan / front pose LOCKED from the ns result; the third view fitted ALONE with a free viewing direction (psi: turn
        about the front view's vertical image axis; eta: tilt about the turned view's horizontal image axis; the projected vertical
        stays vertical), its own scale s3 and its own offset (ox, oy). eta = 0, s3 = s, oy = fy is the plain side view of
        p7_remaining.py. Starts: psi on 24 steps of the circle, eta on 13 steps in [-1.2, 1.2] rad, s3 = s, offsets from the third
        view's box; Powell twice on the best KEEP. Then ALL THREE VIEWS are scored together on the full panel with the same
        Panel6 / Panel score (mean symmetric chamfer distance, px; hidden lines not drawn), the same strip step, the same named-misfit
        listing and overlay (pict_PANEL_MODEL.png: grey drawing, red model, light blue removed projection lines; twice size).
DIAGNOSTICS ONLY (no verdict from them; own model and control alike): env ROLL=1 adds an image-plane turn of the third view (q[5];
the full orthographic view: direction and its turn on the page; files *r); env OBL=1 replaces the orthographic view by an oblique
projection along v = F2 + psi F0 + eta F1 onto the front view's picture plane (cavalier / cabinet type; files *o).
Method check (pict stage): the third view drawn through this file's raster at the plain side pose of a p7_remaining.py result must
give that result's score (CHECK line).
Use: p7_pictorial.py ns PANEL:MODELns [...] | pict PANEL:MODEL [...] | check PANEL:MODEL. Env DEADLINE (default 95), KEEP (6).
Verdict rule (fixed, 30 Dec): matched <= 1.5 px and >= 1.5 px better than the control; close <= 2.5 px and >= 0.5 px better; else not
matched. With Claude (Anthropic)."""
import sys, os, time, json, numpy as np
MODE = sys.argv[1]; MYROWS = sys.argv[2:]; sys.argv = [sys.argv[0]]
SRC6 = open('p7_rescore_old6.py').read(); exec(SRC6[:SRC6.index('rows = ROWS\n')])     # definitions of p7_rescore_old6 (and p7_remaining)
PANELS['12-V'] = ('pg-07.png', tuple(int(v * K7) for v in (148, 262, 362, 447)))        # p7_fig6_fit.py's Fig. 7 box (29 Dec, p7_vii_pose.py)
NSPIN['12-V'] = 4
for m in ('trap', 'para'): FAM[m + 'ns'] = FAM[m]
rows = MYROWS
ROLL = bool(os.environ.get("ROLL")); OBL = bool(os.environ.get("OBL")); SUF = "r" if ROLL else "o" if OBL else ""; ROLLS = np.linspace(-0.8, 0.8, 9) if ROLL else [None]
if MODE == 'ns':
    exec(SRC[SRC.index('for row in rows:'):].replace("f'rem_{pname}_{mname}.png'", "f'pictns_{pname}_{mname}.png'"))
    sys.exit(0)
def frames(x):
    R = rotm(*x[0:3]); F, S = views(R, x[3], x[4]); return R, F
def third_frame(F, psi, eta):
    if OBL:                  # OBLIQUE: projected along v = F2 + psi F0 + eta F1 onto the front view's picture plane (verticals vertical,
        v = F[2] + psi * F[0] + eta * F[1]   # frontal plane true shape; cavalier / cabinet type); rows: image x, image y, viewing direction
        return np.array([F[0] - psi * F[2], F[1] - eta * F[2], v / np.linalg.norm(v)])
    S = np.array([np.cos(psi) * F[0] + np.sin(psi) * F[2], F[1], -np.sin(psi) * F[0] + np.cos(psi) * F[2]])
    return np.array([S[0], np.cos(eta) * S[1] + np.sin(eta) * S[2], -np.sin(eta) * S[1] + np.cos(eta) * S[2]])
def raster3(D, P, x, q):        # top and front at the locked pose x, the third view at q = (psi, eta, s3, ox, oy)
    R, F = frames(x); T = third_frame(F, q[0], q[1]); FL = facelist(P)
    if len(q) > 5: T = np.array([np.cos(q[5]) * T[0] + np.sin(q[5]) * T[1], -np.sin(q[5]) * T[0] + np.cos(q[5]) * T[1], T[2]])   # ROLL: image-plane turn
    im = Image.new('L', (D.shape[1], D.shape[0]), 0); dr = ImageDraw.Draw(im)
    draw(dr, P, FL, R, x[5], np.array([x[6], x[7]]), False, 2)
    draw(dr, P, FL, F, x[5], np.array([x[6], x[8]]), False, 2)
    draw(dr, P, FL, T, q[2], np.array([q[3], q[4]]), False, 2)
    return np.array(im) > 0
def score3(D, dt, P, x, q):
    Rr = raster3(D, P, x, q)
    if Rr.sum() < 30: return 1e3
    return 0.5 * (dt[Rr].mean() + edt(~Rr)[D].mean())
if MODE == 'check':             # plain result through raster3 at eta = 0, s3 = s, oy = fy
    for row in rows:
        pname, mname = row.split(':'); r = json.load(open(f'res_{pname}_{mname}.json')); D, D0 = panel(pname)
        mk = FAM[mname][0]; P = mk(tuple(r['shape'])); x = np.array(r['pose'])
        v = score3(D, edt(~D), P, x, (x[4], 0.0, x[5], x[9], x[8]))
        print(f'CHECK {row}: raster3 at the plain side pose {v:.3f} px; p7_remaining.py result {r["score"]:.3f} px', flush=True)
    sys.exit(0)
for row in rows:
    pname, mname = row.split(':'); stf = f"stp_{pname}_{mname}{SUF}.npz"
    if os.path.exists(f'resp_{pname}_{mname}{SUF}.json'): print(f'ROW {row}: done before; skipped', flush=True); continue
    r = json.load(open(f'res_{pname}_{mname}ns.json')); D, D0 = panel(pname); dt = edt(~D); vb = view_boxes(D)
    mk = FAM[mname][0]; P = mk(tuple(r['shape'])); x = np.array(r['pose'])
    print(f'LOCKED {row}: from {pname}:{mname}ns ({r["score"]:.2f} px, top and front): shape {np.round(r["shape"], 4)}, rot {np.round(x[0:3], 3)}, '
          f'front tilt {x[3]:.3f}, scale {x[5]:.1f}', flush=True)
    print(f'BOXES {pname}: top {vb[0]}, front {vb[1]}, third {vb[2]}', flush=True)
    track = {'f': np.inf, 'y': None}
    def f(q):
        if time.time() - T_START > DEADLINE: raise Timeout()
        if not (0.3 * x[5] < q[2] < 3 * x[5]) or (abs(q[1]) > (3 if OBL else np.pi / 2)) or (OBL and abs(q[0]) > 3): return 1e3
        v = score3(D, dt, P, x, q)
        if v < track['f']: track['f'] = v; track['y'] = np.array(q)
        return v
    if os.path.exists(stf):
        S_ = np.load(stf); cand = list(S_['cand']); done = list(S_['done']); i0 = int(S_['i0']); print(f'ROW {row}: resumed at start {i0} of {len(cand)}', flush=True)
    else:
        cand = []; b = vb[2]; c3 = np.array([(b[0] + b[2]) / 2, (b[1] + b[3]) / 2])
        for psi in (np.linspace(-1.5, 1.5, 25) if OBL else np.linspace(-np.pi, np.pi, 24, endpoint=False)):
            for eta in (np.linspace(-1.5, 1.5, 25) if OBL else np.linspace(-1.2, 1.2, 13)):
                T0 = third_frame(frames(x)[1], psi, eta)
                for rl in ROLLS:
                    T = T0 if rl is None else np.array([np.cos(rl) * T0[0] + np.sin(rl) * T0[1], -np.sin(rl) * T0[0] + np.cos(rl) * T0[1], T0[2]])
                    pr = x[5] * P @ T[:2].T; mid = (pr.max(0) + pr.min(0)) / 2
                    q = np.r_[psi, eta, x[5], c3 - mid] if rl is None else np.r_[psi, eta, x[5], c3 - mid, rl]; cand.append((f(q), q))
        cand.sort(key=lambda t: t[0]); print(f'ROW {row}: {len(cand)} third-view starts, scores {cand[0][0]:.2f} to {cand[-1][0]:.2f} px; refining the best {KEEP} ({time.time() - T_START:.0f} s)', flush=True)
        cand = [c[1] for c in cand[:KEEP]]; done = [np.r_[1e3, c] for c in cand]; i0 = 0
    while i0 < len(cand):
        q = cand[i0]; track['f'] = np.inf; track['y'] = None
        try:
            o = minimize(f, q, method='Powell', options=dict(maxiter=4000, xtol=1e-3, ftol=1e-4))
            o = minimize(f, o.x, method='Powell', options=dict(maxiter=4000, xtol=1e-3, ftol=1e-4))
            done[i0] = np.r_[o.fun, o.x]; print(f'PROGRESS {row}: start {i0} -> {o.fun:.2f} px ({time.time() - T_START:.0f} s)', flush=True); i0 += 1
        except Timeout:
            if track['y'] is not None: cand[i0] = track['y']
            np.savez(stf, cand=np.array(cand), done=np.array(done), i0=i0)
            print(f'PARTIAL {row}: deadline at start {i0}; state saved, run again', flush=True); break
    if i0 < len(cand): continue
    k = int(np.argmin([d[0] for d in done])); fun = done[k][0]; q = done[k][1:]
    print(f'MODEL {row}: {fun:.2f} px, all three views; third view: turn psi {q[0]:.3f} rad ({np.degrees(q[0]):.1f} deg), tilt eta {q[1]:.3f} rad '
          f'({np.degrees(q[1]):.1f} deg), scale {q[2]:.1f} (plan / front {x[5]:.1f}, ratio {q[2] / x[5]:.3f}), offset ({q[3]:.1f}, {q[4]:.1f}) (front y {x[8]:.1f})', flush=True)
    Rr = raster3(D, P, x, q); mf = misfits(D, Rr, vb, row)
    im = np.full(D.shape + (3,), 255, np.uint8); im[D0 & ~D] = [205, 205, 235]; im[D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).resize((D.shape[1] * 2, D.shape[0] * 2), Image.NEAREST).save(f'pict_{pname}_{mname}{SUF}.png')
    json.dump({'row': row, 'score': float(fun), 'shape': r['shape'], 'pose': [float(v) for v in x], 'third': [float(v) for v in q],
               'all': [float(d[0]) for d in done]}, open(f'resp_{pname}_{mname}{SUF}.json', 'w'))
    print(f'RESULT {row}: {fun:.2f} px (refined starts: {", ".join(f"{d[0]:.2f}" for d in done)})', flush=True)
print('FINAL ok' if all(os.path.exists(f'resp_{r_.split(":")[0]}_{r_.split(":")[1]}{SUF}.json') for r_ in rows) else 'FINAL PARTIAL (run again to continue)', flush=True)
