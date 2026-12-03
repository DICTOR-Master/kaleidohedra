import re
def lines(f): return open(f).read().split('\n')
def grab(f, name):
    L = lines(f)
    for i, l in enumerate(L):
        m = re.match(r'(?:noncomputable )?(?:def|abbrev|structure|theorem|lemma) (\S+)', l)
        if m and m.group(1) == name:
            j = i
            if L[i-1].rstrip().endswith('-/'):
                j = i - 1
                while not L[j].startswith('/--'): j -= 1
            k = i + 1
            while k < len(L) and L[k].strip() != '' and (L[k].startswith(' ') or L[k].startswith('|')): k += 1
            return '\n'.join(L[j:k])
    raise SystemExit('missing ' + name + ' in ' + f)
def between(f, a, b):
    s = open(f).read(); i = s.index(a); j = s.index(b, i) + len(b); return s[i:j]
defs = []
for n in ['ZP', 'ZV', 'zpAdd', 'zpNeg', 'zpSub', 'zpMul', 'zpPos', 'zpNonneg', 'zvAdd', 'zvSub', 'zvSmul', 'zvDot', 'zvCross', 'zvDet', 'gold', 'ev', 'evV']:
    defs.append(grab('ZPhi.lean', n))
for n in ['g3', 'zv0', 'perm6N', 'zvD2']:
    defs.append(grab('Builds.lean', n))
for n in ['icoDirs', 'icoTri', 'icoPart', 'icoSg', "icoSg'", 'dodDirs', 'dodTri', 'dodPart', 'dodSg', "dodSg'"]:
    defs.append(grab('BuildData.lean', n))
defs.append('''/-- Corner `i` of triangle `t` of a triangle table. -/
def triAt (tri : List (ℕ × ℕ × ℕ)) (t i : ℕ) : ℕ := g3 (tri.getD t (0, 0, 0)) i

/-- Direction `v` of a direction table. -/
def dirAt (dirs : List ZV) (v : ℕ) : ZV := dirs.getD v zv0

/-- The steps of the build with directions `dirs` and triangles `tri` (`N` cones from the centre `0`), corner `v` placed at
`λ_v` times its direction: two thirds of the edges. -/
noncomputable def stepsOf (dirs : List ZV) (tri : List (ℕ × ℕ × ℕ)) (N : ℕ) (lam : ℕ → ℝ) (t : Fin N) (i : Fin 3) :
    Fin 3 → ℝ :=
  (2 / 3 : ℝ) • (lam (g3 (tri.getD t (0, 0, 0)) i) • evV (dirs.getD (g3 (tri.getD t (0, 0, 0)) i) zv0))

/-- The partner cone across the wall opposite position `k`, from a partner table. -/
def partOf (part : List (ℕ × ℕ × ℕ)) (N : ℕ) (t : Fin N) (k : Fin 3) : Fin N :=
  ⟨g3 (part.getD t (0, 0, 0)) k % N, Nat.mod_lt _ (Nat.pos_of_ne_zero fun h => by subst h; exact t.elim0)⟩

/-- The permutation at the wall opposite position `k`, from a permutation table. -/
def sgOf (sg : List (ℕ × ℕ × ℕ)) (N : ℕ) (t : Fin N) (k : Fin 3) : Equiv.Perm (Fin 3) := perm6N (g3 (sg.getD t (0, 0, 0)) k)''')
surfI = grab('Builds.lean', 'icoSurfOk').replace('icoData.triN', 'triAt icoTri').replace('icoData.dir ', 'dirAt icoDirs ').replace('icoData.dirs', 'icoDirs').replace('icoData.tri.', 'icoTri.').replace('(icoData.dir (', '(dirAt icoDirs (')
surfD = grab('Builds.lean', 'dodSurfOk').replace('dodData.triN', 'triAt dodTri').replace('dodData.dir ', 'dirAt dodDirs ').replace('dodData.dirs', 'dodDirs').replace('dodData.tri.', 'dodTri.').replace('(dodData.dir (', '(dirAt dodDirs (')
assert 'Data' not in surfI and 'Data' not in surfD, (surfI, surfD)
defs += [surfI, surfD]
for n in ['cmap', 'Indep', 'rSolid', 'rSect', 'rPent', 'rPentContact', 'SepPair', 'ClosedFan', 'skinTile', 'skinFinset', 'skinMembers', 'bondGraph']:
    defs.append(grab('Glue.lean', n))
for n in ['sgnZ', 'cycV', 'bools', 'cyc0', 'cube1', 'cyc3', 'Poly']:
    defs.append(grab('GPGraphs.lean', n))
defs.append(between('GPGraphs.lean', 'namespace Poly', 'end Poly'))
defs = [d.replace('Injective (', 'Function.Injective (') for d in defs]
defs.append(grab('GPGraphs.lean', 'listGraph'))
for n in ['dodFaces', 'tiFaces']:
    defs.append(grab('FaceData.lean', n))
for n in ['dodPoly', 'tiPoly']:
    defs.append(grab('GPGraphs.lean', n))
for n in ['gpC20', 'gpC80', 'gpC60', 'gpC240']:
    defs.append(grab('Iso.lean', n))
defs.append(grab('GCOps.lean', 'PG'))
defs.append(between('GCOps.lean', 'namespace PG', 'end PG'))
for n in ['dodPG', 'tiPG', 'gpC180', 'gpC320', 'gpC540', 'gpC960']:
    defs.append(grab('GCOps.lean', n))
for n in ['octStep', 'truncOct']:
    defs.append(grab('OctBody.lean', n))
for n in ['octDirs', 'octTri', 'octPart', 'octSg', "octSg'", 'cubDirs', 'cubTri', 'cubPart', 'cubSg', "cubSg'"]:
    defs.append(grab('OcData.lean', n))
for B in ('oct', 'cub'):
    t = grab('OcBuilds.lean', B + 'SurfOk').replace(B + 'Data.triN', 'triAt ' + B + 'Tri').replace(B + 'Data.dir ', 'dirAt ' + B + 'Dirs ').replace(B + 'Data.dirs', B + 'Dirs').replace(B + 'Data.tri.', B + 'Tri.').replace('(' + B + 'Data.dir (', '(dirAt ' + B + 'Dirs (')
    assert 'Data' not in t, t
    defs.append(t)
for n in ['cubePoly', 'truncOctPoly', 'gpQ3', 'gpTruncOct']:
    defs.append(grab('OcBuilds.lean', n))
for n in ['zc', 'lin3', 'icoFace', 'icoOther', 'netPt', 'inFace3', 'netRange', 'faceTris', 'sameTri', 'netTris', 'nbrsOf', 'gpNet']:
    t = grab('GPNet.lean', n)
    if n == 'icoFace':
        t = t.replace('icoData.dir (icoData.triN f ', 'dirAt icoDirs (triAt icoTri f ')
        assert 'Data' not in t, t
    defs.append(t)
CLS = [(1, 1), (2, 0), (2, 1), (3, 1), (3, 2)]
for h, k in CLS:
    for n in ['Dirs', 'Tri', 'Part', 'Sg', "Sg'"]:
        defs.append(grab('ClassData.lean', f'c{h}{k}' + n))
thms = [
("""/-- **Theorem 8, the whole build.** For a closed fan (the cone-adjacency hypothesis), two different members of skin `d`
have a bond exactly when their small triangles share a side: the bond network is the dual graph of the surface cut into
`(d + 1)²` small triangles per face. -/
theorem global_network {N : ℕ} {s : Fin N → Fin 3 → V} {partner : Fin N → Fin 3 → Fin N}
    {σ σ' : Fin N → Fin 3 → Equiv.Perm (Fin 3)} (hF : ClosedFan s partner σ σ') (d : ℕ) {P Q : Fin N × Tile}
    (hP : inSkin d P.2) (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact s P Q ↔ lineContact (rSect s P) (rSect s Q) := by""",
 "exact DictoHeptahedraProof.global_network ⟨hF.ind, hF.opp, hF.ne, hF.inj, hF.wall, hF.sep⟩ d hP hQ hPQ"),
]
for B, N, nm in (('ico', 20, 'icosahedron'), ('dod', 60, 'dodecahedron')):
    st = f"stepsOf {B}Dirs {B}Tri {N} lam"
    thms.append((f"""/-- **The {nm} build is a closed fan**, proved from exact coordinates, for any positive placement `λ` of the corners
along their directions. -/
theorem {B}_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan ({st}) (partOf {B}Part {N}) (sgOf {B}Sg {N}) (sgOf {B}Sg' {N}) := by""",
        f"have h := DictoHeptahedraProof.{B}_closedFan lam hlam\n  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩"))
    thms.append((f"""/-- The triangles of the {nm} build are the faces of the {'icosahedron' if B == 'ico' else 'pentakis dodecahedron'} (see the definition). -/
theorem {B}_surface : {B}SurfOk = true := by""", f"exact DictoHeptahedraProof.{B}_surface"))
    thms.append((f"""/-- **{nm.capitalize()} build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision.** -/
theorem {B}_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {{P Q : Fin {N} × Tile}} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact ({st}) P Q ↔ lineContact (rSect ({st}) P) (rSect ({st}) Q) := by""",
        f"exact DictoHeptahedraProof.{B}_network lam hlam d hP hQ hPQ"))
    thms.append((f"""/-- Skin `d` of the {nm} build has `{N} (d + 1)²` members. -/
theorem {B}_pieces (d : ℕ) : (skinMembers (N := {N}) d).card = {N} * (d + 1) ^ 2 := by""",
        f"exact DictoHeptahedraProof.{B}_pieces d"))
    thms.append((f"""open Classical in
/-- {nm.capitalize()} build: every member has three bonds; `{N * 3 // 2} (d + 1)²` bonds. -/
theorem {B}_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (∀ P, (bondGraph ({st}) d).degree P = 3) ∧
      (bondGraph ({st}) d).edgeFinset.card = {N * 3 // 2} * (d + 1) ^ 2 := by""",
        f"exact DictoHeptahedraProof.{B}_bonds lam hlam d"))
thms.append((grab('OctBody.lean', 'octBody').split(':= by')[0] + ':= by', 'exact DictoHeptahedraProof.octBody'))
thms.append((grab('OctBody.lean', 'octBody_disjoint').split(':= by')[0] + ':= by', "exact DictoHeptahedraProof.octBody_disjoint h hx hx'"))
for B, N, nm, surf in (('oct', 8, 'octahedron', 'octahedron'), ('cub', 24, 'cube', 'tetrakis hexahedron')):
    st = f"stepsOf {B}Dirs {B}Tri {N} lam"
    thms.append((f"""/-- **The {nm} build is a closed fan**, from exact coordinates. -/
theorem {B}_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan ({st}) (partOf {B}Part {N}) (sgOf {B}Sg {N}) (sgOf {B}Sg' {N}) := by""",
        f"have h := DictoHeptahedraProof.{B}_closedFan lam hlam\n  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩"))
    thms.append((f"""/-- The triangles of the {nm} build are the faces of the {surf}. -/
theorem {B}_surface : {B}SurfOk = true := by""", f"exact DictoHeptahedraProof.{B}_surface"))
    thms.append((f"""/-- {nm.capitalize()} build, skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem {B}_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {{P Q : Fin {N} × Tile}} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact ({st}) P Q ↔ lineContact (rSect ({st}) P) (rSect ({st}) Q) := by""",
        f"exact DictoHeptahedraProof.{B}_network lam hlam d hP hQ hPQ"))
    thms.append((f"""open Classical in
/-- {nm.capitalize()} build: `{N} (d + 1)²` members, three bonds each, `{N * 3 // 2} (d + 1)²` bonds. -/
theorem {B}_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := {N}) d).card = {N} * (d + 1) ^ 2 ∧ (∀ P, (bondGraph ({st}) d).degree P = 3) ∧
      (bondGraph ({st}) d).edgeFinset.card = {N * 3 // 2} * (d + 1) ^ 2 := by""",
        f"exact DictoHeptahedraProof.{B}_bonds lam hlam d"))
thms.append(("""/-- **Swap 1: the octahedron build's body has the bond network of the cube.** -/
theorem oct_skin0_Q3 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf octDirs octTri 8 lam) 0 ≃g gpQ3) := by""", "exact DictoHeptahedraProof.oct_skin0_Q3 lam hlam"))
thms.append(("""/-- **Swap 2: the cube build's body has the bond network of the truncated octahedron** (the octahedron build's body). -/
theorem cub_skin0_truncOct (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf cubDirs cubTri 24 lam) 0 ≃g gpTruncOct) := by""", "exact DictoHeptahedraProof.cub_skin0_truncOct lam hlam"))
for h, k in CLS:
    B = f'c{h}{k}'; N = 20 * (h * h + h * k + k * k)
    st = f"stepsOf {B}Dirs {B}Tri {N} lam"
    thms.append((f"""/-- **The class-({h},{k}) set is a closed fan**, from exact coordinates (convexity certificate). -/
theorem {B}_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan ({st}) (partOf {B}Part {N}) (sgOf {B}Sg {N}) (sgOf {B}Sg' {N}) := by""",
        f"have h := DictoHeptahedraProof.{B}_closedFan lam hlam\n  exact ⟨h.ind, h.opp, h.ne, h.inj, h.wall, h.sep⟩"))
    thms.append((f"""/-- Class ({h},{k}), skin `d`: the bond network is the dual graph of the `(d + 1)²` subdivision. -/
theorem {B}_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {{P Q : Fin {N} × Tile}} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact ({st}) P Q ↔ lineContact (rSect ({st}) P) (rSect ({st}) Q) := by""",
        f"exact DictoHeptahedraProof.{B}_network lam hlam d hP hQ hPQ"))
    thms.append((f"""open Classical in
/-- Class ({h},{k}): `{N} (d + 1)²` members, three bonds each, `{N * 3 // 2} (d + 1)²` bonds. -/
theorem {B}_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := {N}) d).card = {N} * (d + 1) ^ 2 ∧ (∀ P, (bondGraph ({st}) d).degree P = 3) ∧
      (bondGraph ({st}) d).edgeFinset.card = {N * 3 // 2} * (d + 1) ^ 2 := by""",
        f"exact DictoHeptahedraProof.{B}_bonds lam hlam d"))
    thms.append((f"""/-- **Class ({h},{k}): the body's bond network is GP({h},{k})**, built from the lattice net. -/
theorem {B}_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph ({st}) 0 ≃g gpNet {h} {k} {N}) := by""",
        f"have e : netTris {h} {k} = DictoHeptahedraProof.netTris {h} {k} := by decide +kernel\n  unfold gpNet\n  rw [e]\n  exact DictoHeptahedraProof.{B}_body_GP lam hlam"))
for nm, B, N, d, g, txt in (("ico_skin0_C20", 'ico', 20, 0, 'gpC20', 'Icosahedron build, skin 0: C20 = GP(1,0)'),
                            ("ico_skin1_C80", 'ico', 20, 1, 'gpC80', 'Icosahedron build, skin 1: C80 = GP(2,0)'),
                            ("dod_skin0_C60", 'dod', 60, 0, 'gpC60', 'Dodecahedron build, skin 0: C60 = GP(1,1)'),
                            ("dod_skin1_C240", 'dod', 60, 1, 'gpC240', 'Dodecahedron build, skin 1: C240 = GP(2,2)'),
                            ("ico_skin2_C180", 'ico', 20, 2, 'gpC180', 'Icosahedron build, skin 2: C180 = GP(3,0)'),
                            ("ico_skin3_C320", 'ico', 20, 3, 'gpC320', 'Icosahedron build, skin 3: C320 = GP(4,0)'),
                            ("dod_skin2_C540", 'dod', 60, 2, 'gpC540', 'Dodecahedron build, skin 2: C540 = GP(3,3)'),
                            ("dod_skin3_C960", 'dod', 60, 3, 'gpC960', 'Dodecahedron build, skin 3: C960 = GP(4,4)')):
    thms.append((f"""/-- **{txt}.** -/
theorem {nm} (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (stepsOf {B}Dirs {B}Tri {N} lam) {d} ≃g {g}) := by""", f"exact DictoHeptahedraProof.{nm} lam hlam"))
intro = """/-! ## Theorem 8 for the whole build; the icosahedron and dodecahedron builds

A closed fan (`ClosedFan`) is the cone-adjacency hypothesis: independent steps per cone; across each wall a partner cone
sharing two steps, its third step strictly on the other side; any two cones that are not partners separated by a linear form
vanishing at most along one edge ray. The two concrete builds are given by exact data in `ℤ[φ]` (`a + b φ` as `(a, b)`) and
are proved to be closed fans from their coordinates. The Goldberg graphs are built from coordinates (dodecahedron,
truncated icosahedron), the chamfer (Goldberg–Coxeter operation GC(2,0)) and the leapfrog (GC(1,1)). -/

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

"""
names = ['global_network', 'ico_closedFan', 'ico_surface', 'ico_network', 'ico_pieces', 'ico_bonds', 'dod_closedFan',
         'dod_surface', 'dod_network', 'dod_pieces', 'dod_bonds', 'ico_skin0_C20', 'ico_skin1_C80', 'dod_skin0_C60', 'dod_skin1_C240',
         'ico_skin2_C180', 'ico_skin3_C320', 'dod_skin2_C540', 'dod_skin3_C960',
         'octBody', 'octBody_disjoint', 'oct_closedFan', 'oct_surface', 'oct_network', 'oct_bonds', 'cub_closedFan',
         'cub_surface', 'cub_network', 'cub_bonds', 'oct_skin0_Q3', 'cub_skin0_truncOct'] + \
        [f'c{h}{k}_{x}' for h, k in [(1, 1), (2, 0), (2, 1), (3, 1), (3, 2)] for x in ('closedFan', 'network', 'bonds', 'body_GP')]
def build(orig, proof):
    k = orig.rstrip().rfind('end DictoHeptahedra')
    body = "\n\n".join(defs) + "\n\n" + "\n\n".join(h + "\n  " + (p if proof else "sorry") for h, p in thms)
    return orig[:k] + intro + body + "\n\nend DictoHeptahedra\n"
open('Challenge.lean', 'w').write(build(open('Challenge.m1.lean').read(), False))
open('Solution.lean', 'w').write(build(open('Solution.m1.lean').read(), True))
open('names_m1b.txt', 'w').write("\n".join(names))
print(len(defs), len(thms))
