# Figures of the corner-variants paper (30 Dec 2026; with Claude (Anthropic)). Successor of the study render render_corner.py.
# Geometry: the exact Q(sqrt5) setup of the study script whole_shells.py (cones from one apex over every triangle of #126's face
# split whose face does not contain the apex; each cone cut at three corners by a third, keeping the apex); converted to floating
# point here for drawing only. Build pieces H(T) + sum n_i a_i (element colour); window pieces, the same piece turned (darker).
# usage: python fig_corner.py STUDY_SCRIPTS_DIR OUTDIR MARK.png
import os, sys, itertools
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from figkit import *
STUDY, OUT, MARK = (os.path.abspath(a) for a in sys.argv[1:4])
os.chdir(STUDY); sys.argv = [sys.argv[0], 'none']
src = open('whole_shells.py').read().split("if mode == 'check':")[0]; exec(src)
os.chdir(HERE)
LET = dict(dodecahedron='D', icosahedron='I', cube='C', tetrahedron='T', octahedron='O')

def bodies(apex):
    os.environ['APEX'] = apex
    return {nm: setup(nm) for nm in ORDER}

def piece_faces(T, kind, c, scale):
    P, _n = poly(T, kind, c); P = fl(P) * scale; out = []
    for F in FACES:
        f = P[F]; cc = f.mean(0); nrm = newell_raw(f); u = f[0] - cc; w = np.cross(nrm, u)
        out.append(f[np.argsort([np.arctan2((x - cc) @ w, (x - cc) @ u) for x in f])])
    return out, P.mean(0)

def newell_raw(f):
    n = np.cross(f[1] - f[0], f[2] - f[0])
    for i in range(3, len(f)):
        m = np.cross(f[1] - f[0], f[i] - f[0])
        if np.linalg.norm(m) > np.linalg.norm(n): n = m
    return n

def build(body, scale, depth):
    """list of (faces, centre, turned) for the body and whole shells 1..depth"""
    out = []
    for T in body:
        for d in range(depth + 1):
            for n in comps(d):
                f, c = piece_faces(T, 'H', tuple(2 * x for x in n), scale); out.append((f, c, False))
            if d >= 1:
                for m in comps(d - 1):
                    f, c = piece_faces(T, 'W', tuple(2 * x for x in m), scale); out.append((f, c, True))
    return out

def scene_of(pieces, col, apex=True, glass=None, lw=1.1):
    """pieces drawn opaque; faces shared exactly by two pieces (inside the build) left out so that painter's order stays clean"""
    key = lambda f: tuple(sorted(tuple(np.round(x, 6)) for x in f))
    cnt = {}
    for fs, c, t in pieces:
        for f in fs: cnt[key(f)] = cnt.get(key(f), 0) + 1
    sc = Scene(); base = rgb(col); dark = base * 0.52
    for fs, c, t in pieces:
        keep = [f for f in fs if cnt[key(f)] == 1]
        if keep: sc.solid(keep, dark if t else base, centre=c, lw=lw)
    if glass is not None: sc.glass(glass, alpha=0.18, enclosing=True, lw=0.9)
    if apex: sc.point(np.zeros(3), size=20, lw=2.5)
    return sc

def solid_faces(body, scale):
    pts = [np.zeros(3)] + [vf(X) * 3 * scale for T in body for X in T]
    return hull_faces(np.array(pts))

R0 = view(22, -58)
def column_scale(scenes, w, h, R=R0):
    return fit_scale(scenes, R, w, h, pad=0.05)

# ---------- Figure 1: the corner variants, body and body + whole shell 1 ----------
B = bodies('corner')
cv = Canvas(1640, 'The corner variants of the five Platonic solids',
            'Each solid cut into cones from one corner (black dot) over the faces that do not contain it, the faces split as in #126; '
            'every cone cut at its three other corners by a third, keeping the corner. Top: the body. Bottom: the body and whole shell 1. '
            'Element colour: body pieces and pieces moved outward; darker: the same piece turned, filling a window.', MARK, COL['D'])
Y0 = cv.top + 70; CW = (W - 120) / 5; RH = (cv.bottom - Y0) / 2
for i, nm in enumerate(ORDER):
    body, scale, _ = B[nm]; col = COL[LET[nm]]; N = len(body)
    s0 = scene_of(build(body, scale, 0), col, glass=solid_faces(body, scale))
    s1 = scene_of(build(body, scale, 1), col)
    x0 = 60 + i * CW
    cv.dr.text((x0 + CW / 2, Y0 - 66), f'{LET[nm]}  {nm}', fill=tuple(int(c * 0.72) for c in col), font=font(46, True), anchor='ma')
    box = {}
    def fn(w, h, sc, box=box, s0=s0, s1=s1):
        return render(sc, R0, w, h, pad=0.05)
    cv.panel(x0, Y0, CW, RH, lambda w, h, s=s0, f=fn: f(w, h, s), f'{N} piece' + ('s' if N > 1 else ''),
             'the body, in the solid (glass)', lh=110)
    cv.panel(x0, Y0 + RH, CW, RH, lambda w, h, s=s1, f=fn: f(w, h, s), f'{5 * N} pieces',
             f'body + whole shell 1; {N} turned', lh=110)
E1 = cv.save(os.path.join(OUT, 'fig1-corner-variants.png')); print('fig1 edges touching', E1)

# ---------- Figure 2: apex at an edge midpoint and at a face centre (bodies) ----------
cv = Canvas(1560, 'The same cut from an edge midpoint and from a face centre',
            'Top: cones from the midpoint of an edge (black dot). Bottom: cones from the centre of a face (black dot). Each body in its '
            'solid (glass); faces split as in #126, each cone cut at its three other corners by a third.', MARK, COL['D'])
Y0 = cv.top + 70; RH = (cv.bottom - Y0) / 2
BE, BF = bodies('edge'), bodies('face')
for i, nm in enumerate(ORDER):
    col = COL[LET[nm]]; x0 = 60 + i * CW
    cv.dr.text((x0 + CW / 2, Y0 - 66), f'{LET[nm]}  {nm}', fill=tuple(int(c * 0.72) for c in col), font=font(46, True), anchor='ma')
    for r, (BB, what) in enumerate(((BE, 'edge midpoint'), (BF, 'face centre'))):
        body, scale, _ = BB[nm]; N = len(body)
        sc = scene_of(build(body, scale, 0), col, glass=solid_faces(body, scale))
        cv.panel(x0, Y0 + r * RH, CW, RH, lambda w, h, s=sc: render(s, R0, w, h, pad=0.06), f'{N} pieces', f'from {"an" if what[0] == "e" else "a"} {what}', lh=110)
E2 = cv.save(os.path.join(OUT, 'fig2-edge-face-apex.png')); print('fig2 edges touching', E2)

# ---------- Figure 3: the tetrahedron's corner variant and the octahedron's face-centre cone: one piece ----------
body, scale, _ = B['tetrahedron']
os.environ['APEX'] = 'face'; ob, oscale, _ = setup('octahedron')
def reg(T):
    p = [np.zeros(3)] + [vf(X) for X in T]; L = [np.sum((a - b) ** 2) for a, b in itertools.combinations(p, 2)]
    return max(L) - min(L) < 1e-9 * max(L)
oT = [T for T in ob if reg(T)]; assert len(oT) == 1, len(oT)
tet = lambda T, s: [np.zeros(3)] + [vf(X) * 3 * s for X in T]
cv = Canvas(1250, 'One piece in two solids; one bottle length',
            'The regular tetrahedron cut from a corner is one cone; the same regular cone is the octahedron\'s cone from a face centre over '
            'the opposite face. Its piece has edges of two lengths, 1 and 2 units, all along the 12 port directions of node A.', MARK, COL['T'])
Y0 = cv.top + 30; PW = (W - 120) / 3; PH = cv.bottom - Y0
sA = scene_of(build(body, scale, 0), COL['T'], glass=hull_faces(np.array(tet(body[0], scale))))
sB = scene_of(build(oT, oscale, 0), COL['O'], glass=solid_faces(ob, oscale))
sB.glass(hull_faces(np.array(tet(oT[0], oscale))), alpha=0.22, lw=1.2)
sC = scene_of(build(body, scale, 1), COL['T'])
def ax_view(T, s):
    t = tet(T, s); a = np.mean(t[1:], 0); return view(14, -62, pre=axis_frame(a, t[1]))
Ra, Rb = ax_view(body[0], scale), ax_view(oT[0], oscale)
cv.panel(60, Y0, PW, PH, lambda w, h: render(sA, Ra, w, h, pad=0.07), "T: the corner variant",
         'one cone: the regular tetrahedron (glass) from one corner (black dot)', lh=130)
cv.panel(60 + PW, Y0, PW, PH, lambda w, h: render(sB, Rb, w, h, pad=0.07), "O: the same piece",
         "from a face centre (black dot) of the octahedron (glass), over the opposite face", lh=130)
cv.panel(60 + 2 * PW, Y0, PW, PH, lambda w, h: render(sC, R0, w, h, pad=0.07), "T: 5 pieces",
         "body + whole shell 1, one bottle length: the PET build", lh=130)
E3 = cv.save(os.path.join(OUT, 'fig3-shared-piece.png')); print('fig3 edges touching', E3)
print('FINAL ok' if not any(E1 + E2 + E3) else 'FINAL FAIL: a panel touches its canvas edge')
