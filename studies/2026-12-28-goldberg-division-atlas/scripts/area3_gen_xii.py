"""Area 3 Lean (29 Dec 2026): writes lean/Area3XII.lean, the 24th of the truncated octahedron (6-XII) as an instance of the
orbit-cone lemma. Data: the 24 rotation matrices and the 24 vertices of HexaXII.lean (Part II), the table pi24 with
rot j (vtx k) = vtx (pi24 j k), and for each corner of toPts (Hepta7XXII.lean) its index among the vertices. With Claude (Anthropic)."""
import os, sys
ROT = [[[1,0,0],[0,1,0],[0,0,1]],[[1,0,0],[0,-1,0],[0,0,-1]],[[-1,0,0],[0,1,0],[0,0,-1]],[[-1,0,0],[0,-1,0],[0,0,1]],
 [[1,0,0],[0,0,1],[0,-1,0]],[[1,0,0],[0,0,-1],[0,1,0]],[[-1,0,0],[0,0,1],[0,1,0]],[[-1,0,0],[0,0,-1],[0,-1,0]],
 [[0,1,0],[1,0,0],[0,0,-1]],[[0,1,0],[-1,0,0],[0,0,1]],[[0,-1,0],[1,0,0],[0,0,1]],[[0,-1,0],[-1,0,0],[0,0,-1]],
 [[0,1,0],[0,0,1],[1,0,0]],[[0,1,0],[0,0,-1],[-1,0,0]],[[0,-1,0],[0,0,1],[-1,0,0]],[[0,-1,0],[0,0,-1],[1,0,0]],
 [[0,0,1],[1,0,0],[0,1,0]],[[0,0,1],[-1,0,0],[0,-1,0]],[[0,0,-1],[1,0,0],[0,-1,0]],[[0,0,-1],[-1,0,0],[0,1,0]],
 [[0,0,1],[0,1,0],[-1,0,0]],[[0,0,1],[0,-1,0],[1,0,0]],[[0,0,-1],[0,1,0],[1,0,0]],[[0,0,-1],[0,-1,0],[-1,0,0]]]
VZ = [(0,1,2),(0,-1,-2),(0,1,-2),(0,-1,2),(0,2,-1),(0,-2,1),(0,2,1),(0,-2,-1),(1,0,-2),(1,0,2),(-1,0,2),(-1,0,-2),
 (1,2,0),(1,-2,0),(-1,2,0),(-1,-2,0),(2,0,1),(2,0,-1),(-2,0,-1),(-2,0,1),(2,1,0),(2,-1,0),(-2,1,0),(-2,-1,0)]
TOPTS = [(2,1,0),(2,0,1),(2,0,-1),(2,-1,0),(-2,1,0),(-2,0,1),(-2,0,-1),(-2,-1,0),(1,2,0),(0,2,1),(0,2,-1),(-1,2,0),
 (1,-2,0),(0,-2,1),(0,-2,-1),(-1,-2,0),(1,0,2),(0,1,2),(0,-1,2),(-1,0,2),(1,0,-2),(0,1,-2),(0,-1,-2),(-1,0,-2)]
mv = lambda A, v: tuple(sum(A[i][l] * v[l] for l in range(3)) for i in range(3))
PI = [[VZ.index(mv(A, v)) for v in VZ] for A in ROT]
assert all(PI[j][0] == j for j in range(24)) and all(sorted(r) == list(range(24)) for r in PI)
mat = lambda rows: '![' + ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in rows) + ']'
rz = ',\n  '.join(mat(A) for A in ROT); pi = ',\n  '.join('![' + ', '.join(str(x) for x in r) + ']' for r in PI)
fwd = '\n'.join(f'    · exact ⟨{VZ.index(p)}, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩' for p in TOPTS)
vzs = ',\n  '.join('![' + ', '.join(str(x) for x in v) + ']' for v in VZ)
MID = [((0,1,2),(0,-1,-2)), ((0,1,2),(0,1,2)), ((1,0,2),(-1,0,2)), ((2,1,0),(0,1,2)), ((-2,1,0),(0,1,2)), ((1,0,2),(0,1,2)), ((-1,0,2),(0,1,2)), ((0,1,2),(0,2,1))]
vec = lambda v: '!₂[' + ', '.join(str(x) for x in v) + ']'
mids = '\n'.join(f'    · exact mid_mem_truncOct (a := {vec(a)}) (b := {vec(b)}) (by norm_num [toPts]) (by norm_num [toPts])\n        (by ext i; fin_cases i <;> simp <;> norm_num)' for a, b in MID)
out = f'''import Area3Instances
/-!
# Area 3 (29 Dec 2026): 6-XII as the 24th of the truncated octahedron (orbit-cone lemma)

Written by `scripts/area3_gen_xii.py` of the atlas study. The 24 rotations of the cube (`rot24`, the matrices of Part II's
`HexaXII.lean`, here as integers) permute the 24 corners `vtx24` of the truncated octahedron (`rot24_vtx`, table `pi24`,
checked on integers by `decide`), so they map it onto itself, and the orbit-cone lemma gives: the part of the truncated
octahedron nearest to the corner `(0, 1, 2)` fills space (`area3_6XII`). That cone is the sector `|x| ≤ y ≤ z`
(`orbitCone_vtx24`), and Goldberg's 6-XII as Part II types it (eight corners, `goldberg6XII` of `Statement.lean`) lies in
the part (`goldberg6XII_subset`); that it is the whole part is the exact check `area3_rows.py` (the corners agree), not
Lean. Part II's own proof that `goldberg6XII` fills space (`goldberg6XII_fillsSpace`, `HexaXII.lean`) is in another lane of the
library and cannot be imported together with the files of Parts III to VII. With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- the 24 rotation matrices of the cube, as integers -/
def rotZ24 : Fin 24 → Fin 3 → Fin 3 → ℤ := ![
  {rz}]

/-- the 24 corners of the truncated octahedron, `vz24 k = rotZ24 k (0, 1, 2)` -/
def vz24 : Fin 24 → Fin 3 → ℤ := ![
  {vzs}]

/-- `rot j (vtx k) = vtx (pi24 j k)` -/
def pi24 : Fin 24 → Fin 24 → Fin 24 := ![
  {pi}]

theorem rotZ24_ortho : ∀ k, rotZ24 k 0 0 * rotZ24 k 0 0 + rotZ24 k 1 0 * rotZ24 k 1 0 + rotZ24 k 2 0 * rotZ24 k 2 0 = 1 ∧
    rotZ24 k 0 1 * rotZ24 k 0 1 + rotZ24 k 1 1 * rotZ24 k 1 1 + rotZ24 k 2 1 * rotZ24 k 2 1 = 1 ∧
    rotZ24 k 0 2 * rotZ24 k 0 2 + rotZ24 k 1 2 * rotZ24 k 1 2 + rotZ24 k 2 2 * rotZ24 k 2 2 = 1 ∧
    rotZ24 k 0 0 * rotZ24 k 0 1 + rotZ24 k 1 0 * rotZ24 k 1 1 + rotZ24 k 2 0 * rotZ24 k 2 1 = 0 ∧
    rotZ24 k 0 0 * rotZ24 k 0 2 + rotZ24 k 1 0 * rotZ24 k 1 2 + rotZ24 k 2 0 * rotZ24 k 2 2 = 0 ∧
    rotZ24 k 0 1 * rotZ24 k 0 2 + rotZ24 k 1 1 * rotZ24 k 1 2 + rotZ24 k 2 1 * rotZ24 k 2 2 = 0 := by decide +kernel

theorem permZ : ∀ j k i, rotZ24 j i 0 * vz24 k 0 + rotZ24 j i 1 * vz24 k 1 + rotZ24 j i 2 * vz24 k 2 = vz24 (pi24 j k) i := by
  decide +kernel

theorem pi24_zero : ∀ j, pi24 j 0 = j := by decide +kernel

theorem vz24_inj : Function.Injective vz24 := by decide +kernel

def rotM24 (k : Fin 24) : Fin 3 → Fin 3 → ℝ := fun i l => (rotZ24 k i l : ℝ)

theorem rotM24_ortho (k : Fin 24) : OrthoR (rotM24 k) := by
  have h := rotZ24_ortho k
  unfold OrthoR rotM24
  exact_mod_cast h

/-- the 24 rotations of the cube -/
noncomputable def rot24 (k : Fin 24) : Space ≃ᵃⁱ[ℝ] Space := isoR (rotM24 k) (rotM24_ortho k) 0

noncomputable def vtx24 (k : Fin 24) : Space := !₂[(vz24 k 0 : ℝ), vz24 k 1, vz24 k 2]

theorem vtx24_coord (m : Fin 24) (i : Fin 3) : vtx24 m i = (vz24 m i : ℝ) := by
  fin_cases i <;> simp [vtx24]

theorem rot24_vtx (j k : Fin 24) : rot24 j (vtx24 k) = vtx24 (pi24 j k) := by
  ext i
  have h := permZ j k i
  simp only [rot24, isoR_coord, vtx24_coord, rotM24, PiLp.zero_apply, zero_add]
  exact_mod_cast h

theorem vtx24_inj : Function.Injective vtx24 := fun a b h => by
  apply vz24_inj
  funext i
  have e := congrArg (fun z : Space => z i) h
  simp only [vtx24_coord] at e
  exact_mod_cast e

theorem rot24_range (j : Fin 24) : rot24 j '' Set.range vtx24 = Set.range vtx24 := by
  apply Set.Subset.antisymm
  · rintro _ ⟨_, ⟨k, rfl⟩, rfl⟩; exact ⟨pi24 j k, (rot24_vtx j k).symm⟩
  · have finj : Function.Injective (pi24 j) := fun a b hab =>
      vtx24_inj ((rot24 j).injective (by rw [rot24_vtx, rot24_vtx, hab]))
    rintro _ ⟨k, rfl⟩
    obtain ⟨m, rfl⟩ := Finite.injective_iff_surjective.mp finj k
    exact ⟨vtx24 m, ⟨m, rfl⟩, rot24_vtx j m⟩

set_option maxHeartbeats 4000000 in
/-- the corners of `truncOct` are the 24 corners `vtx24` -/
theorem toPts_eq : toPts = Set.range vtx24 := by
  ext z
  constructor
  · intro hz
    simp only [toPts, mem_insert_iff, mem_singleton_iff] at hz
    rcases hz with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
{fwd}
  · rintro ⟨k, rfl⟩
    fin_cases k <;> norm_num [vtx24, vz24, toPts]

theorem rot24_truncOct (j : Fin 24) : rot24 j '' truncOct = truncOct := by
  rw [truncOct, image_hull, toPts_eq, rot24_range j]

/-- **6-XII as the 24th of the truncated octahedron**: the part nearest to the corner `(0, 1, 2)` among the 24 corners -/
theorem area3_6XII : FillsSpace (truncOct ∩ orbitCone vtx24) :=
  fillsSpace_orbitCone truncOct_fillsSpace isCompact_truncOct7 (convex_convexHull ℝ _) vtx24 vtx24_inj rot24
    (fun j x y => inner_isoR0 _ _ x y) rot24_truncOct (fun j => by rw [rot24_vtx, pi24_zero]) (fun j k => ⟨_, rot24_vtx j k⟩)

set_option maxHeartbeats 4000000 in
/-- the cone of 6-XII is the sector `|x| ≤ y ≤ z` -/
theorem orbitCone_vtx24 : orbitCone vtx24 = {{z | z 0 ≤ z 1 ∧ -z 0 ≤ z 1 ∧ z 1 ≤ z 2}} := by
  ext z
  change (∀ k, inner ℝ (vtx24 k) z ≤ inner ℝ (vtx24 0) z) ↔ z 0 ≤ z 1 ∧ -z 0 ≤ z 1 ∧ z 1 ≤ z 2
  constructor
  · intro h
    have h9 := h 9; have h10 := h 10; have h6 := h 6
    simp [inner3, vtx24, vz24] at h9 h10 h6
    exact ⟨by linarith, by linarith, by linarith⟩
  · rintro ⟨h1, h2, h3⟩ k
    fin_cases k <;> simp [inner3, vtx24, vz24] <;> linarith

theorem mid_mem_truncOct {{a b m : Space}} (ha : a ∈ toPts) (hb : b ∈ toPts) (hm : m = (1 / 2 : ℝ) • a + (1 / 2 : ℝ) • b) :
    m ∈ truncOct := by
  rw [hm]
  exact (convex_convexHull ℝ toPts) (subset_convexHull ℝ _ ha) (subset_convexHull ℝ _ hb) (by norm_num) (by norm_num)
    (by norm_num)

set_option maxHeartbeats 4000000 in
/-- Goldberg's 6-XII as Part II types it lies in the 24th of the truncated octahedron -/
theorem goldberg6XII_subset : goldberg6XII ⊆ truncOct ∩ orbitCone vtx24 := by
  refine subset_inter (convexHull_min ?_ (convex_convexHull ℝ _)) (convexHull_min ?_ (convex_orbitCone _))
  · intro v hv
    simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
{mids}
  · intro v hv
    rw [orbitCone_vtx24]
    simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> refine ⟨?_, ?_, ?_⟩ <;> simp <;> norm_num

#print axioms area3_6XII
#print axioms orbitCone_vtx24
#print axioms goldberg6XII_subset
end GoldbergRevisited
'''
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lean', 'Area3XII.lean'), 'w').write(out.replace('{{', '{').replace('}}', '}'))
print('wrote lean/Area3XII.lean; pi24 rows are permutations, pi24 j 0 = j: ok')
