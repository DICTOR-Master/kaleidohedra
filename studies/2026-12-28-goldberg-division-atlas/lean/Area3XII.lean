import Area3Instances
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
  ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]],
  ![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]],
  ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]],
  ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]],
  ![![1, 0, 0], ![0, 0, 1], ![0, -1, 0]],
  ![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]],
  ![![-1, 0, 0], ![0, 0, 1], ![0, 1, 0]],
  ![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]],
  ![![0, 1, 0], ![1, 0, 0], ![0, 0, -1]],
  ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]],
  ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]],
  ![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]],
  ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]],
  ![![0, 1, 0], ![0, 0, -1], ![-1, 0, 0]],
  ![![0, -1, 0], ![0, 0, 1], ![-1, 0, 0]],
  ![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]],
  ![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]],
  ![![0, 0, 1], ![-1, 0, 0], ![0, -1, 0]],
  ![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]],
  ![![0, 0, -1], ![-1, 0, 0], ![0, 1, 0]],
  ![![0, 0, 1], ![0, 1, 0], ![-1, 0, 0]],
  ![![0, 0, 1], ![0, -1, 0], ![1, 0, 0]],
  ![![0, 0, -1], ![0, 1, 0], ![1, 0, 0]],
  ![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]]]

/-- the 24 corners of the truncated octahedron, `vz24 k = rotZ24 k (0, 1, 2)` -/
def vz24 : Fin 24 → Fin 3 → ℤ := ![
  ![0, 1, 2],
  ![0, -1, -2],
  ![0, 1, -2],
  ![0, -1, 2],
  ![0, 2, -1],
  ![0, -2, 1],
  ![0, 2, 1],
  ![0, -2, -1],
  ![1, 0, -2],
  ![1, 0, 2],
  ![-1, 0, 2],
  ![-1, 0, -2],
  ![1, 2, 0],
  ![1, -2, 0],
  ![-1, 2, 0],
  ![-1, -2, 0],
  ![2, 0, 1],
  ![2, 0, -1],
  ![-2, 0, -1],
  ![-2, 0, 1],
  ![2, 1, 0],
  ![2, -1, 0],
  ![-2, 1, 0],
  ![-2, -1, 0]]

/-- `rot j (vtx k) = vtx (pi24 j k)` -/
def pi24 : Fin 24 → Fin 24 → Fin 24 := ![
  ![0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23],
  ![1, 0, 3, 2, 5, 4, 7, 6, 9, 8, 11, 10, 13, 12, 15, 14, 17, 16, 19, 18, 21, 20, 23, 22],
  ![2, 3, 0, 1, 6, 7, 4, 5, 10, 11, 8, 9, 14, 15, 12, 13, 18, 19, 16, 17, 22, 23, 20, 21],
  ![3, 2, 1, 0, 7, 6, 5, 4, 11, 10, 9, 8, 15, 14, 13, 12, 19, 18, 17, 16, 23, 22, 21, 20],
  ![4, 5, 7, 6, 1, 0, 2, 3, 13, 12, 14, 15, 8, 9, 11, 10, 20, 21, 23, 22, 17, 16, 18, 19],
  ![5, 4, 6, 7, 0, 1, 3, 2, 12, 13, 15, 14, 9, 8, 10, 11, 21, 20, 22, 23, 16, 17, 19, 18],
  ![6, 7, 5, 4, 3, 2, 0, 1, 15, 14, 12, 13, 10, 11, 9, 8, 22, 23, 21, 20, 19, 18, 16, 17],
  ![7, 6, 4, 5, 2, 3, 1, 0, 14, 15, 13, 12, 11, 10, 8, 9, 23, 22, 20, 21, 18, 19, 17, 16],
  ![8, 10, 9, 11, 16, 18, 17, 19, 0, 2, 1, 3, 20, 22, 21, 23, 4, 6, 5, 7, 12, 14, 13, 15],
  ![9, 11, 8, 10, 17, 19, 16, 18, 1, 3, 0, 2, 21, 23, 20, 22, 5, 7, 4, 6, 13, 15, 12, 14],
  ![10, 8, 11, 9, 18, 16, 19, 17, 2, 0, 3, 1, 22, 20, 23, 21, 6, 4, 7, 5, 14, 12, 15, 13],
  ![11, 9, 10, 8, 19, 17, 18, 16, 3, 1, 2, 0, 23, 21, 22, 20, 7, 5, 6, 4, 15, 13, 14, 12],
  ![12, 15, 13, 14, 21, 22, 20, 23, 5, 6, 4, 7, 16, 19, 17, 18, 0, 3, 1, 2, 9, 10, 8, 11],
  ![13, 14, 12, 15, 20, 23, 21, 22, 4, 7, 5, 6, 17, 18, 16, 19, 1, 2, 0, 3, 8, 11, 9, 10],
  ![14, 13, 15, 12, 23, 20, 22, 21, 7, 4, 6, 5, 18, 17, 19, 16, 2, 1, 3, 0, 11, 8, 10, 9],
  ![15, 12, 14, 13, 22, 21, 23, 20, 6, 5, 7, 4, 19, 16, 18, 17, 3, 0, 2, 1, 10, 9, 11, 8],
  ![16, 18, 19, 17, 10, 8, 9, 11, 22, 20, 21, 23, 0, 2, 3, 1, 12, 14, 15, 13, 6, 4, 5, 7],
  ![17, 19, 18, 16, 11, 9, 8, 10, 23, 21, 20, 22, 1, 3, 2, 0, 13, 15, 14, 12, 7, 5, 4, 6],
  ![18, 16, 17, 19, 8, 10, 11, 9, 20, 22, 23, 21, 2, 0, 1, 3, 14, 12, 13, 15, 4, 6, 7, 5],
  ![19, 17, 16, 18, 9, 11, 10, 8, 21, 23, 22, 20, 3, 1, 0, 2, 15, 13, 12, 14, 5, 7, 6, 4],
  ![20, 23, 22, 21, 14, 13, 12, 15, 18, 17, 16, 19, 4, 7, 6, 5, 8, 11, 10, 9, 2, 1, 0, 3],
  ![21, 22, 23, 20, 15, 12, 13, 14, 19, 16, 17, 18, 5, 6, 7, 4, 9, 10, 11, 8, 3, 0, 1, 2],
  ![22, 21, 20, 23, 12, 15, 14, 13, 16, 19, 18, 17, 6, 5, 4, 7, 10, 9, 8, 11, 0, 3, 2, 1],
  ![23, 20, 21, 22, 13, 14, 15, 12, 17, 18, 19, 16, 7, 4, 5, 6, 11, 8, 9, 10, 1, 2, 3, 0]]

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
    · exact ⟨20, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨16, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨17, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨21, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨22, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨19, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨18, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨23, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨12, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨6, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨4, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨14, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨13, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨5, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨7, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨15, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨9, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨0, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨3, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨10, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨8, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨2, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨1, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
    · exact ⟨11, by ext i; fin_cases i <;> simp [vtx24, vz24]⟩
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
theorem orbitCone_vtx24 : orbitCone vtx24 = {z | z 0 ≤ z 1 ∧ -z 0 ≤ z 1 ∧ z 1 ≤ z 2} := by
  ext z
  change (∀ k, inner ℝ (vtx24 k) z ≤ inner ℝ (vtx24 0) z) ↔ z 0 ≤ z 1 ∧ -z 0 ≤ z 1 ∧ z 1 ≤ z 2
  constructor
  · intro h
    have h9 := h 9; have h10 := h 10; have h6 := h 6
    simp [inner3, vtx24, vz24] at h9 h10 h6
    exact ⟨by linarith, by linarith, by linarith⟩
  · rintro ⟨h1, h2, h3⟩ k
    fin_cases k <;> simp [inner3, vtx24, vz24] <;> linarith

theorem mid_mem_truncOct {a b m : Space} (ha : a ∈ toPts) (hb : b ∈ toPts) (hm : m = (1 / 2 : ℝ) • a + (1 / 2 : ℝ) • b) :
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
    · exact mid_mem_truncOct (a := !₂[0, 1, 2]) (b := !₂[0, -1, -2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[0, 1, 2]) (b := !₂[0, 1, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[1, 0, 2]) (b := !₂[-1, 0, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[2, 1, 0]) (b := !₂[0, 1, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[-2, 1, 0]) (b := !₂[0, 1, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[1, 0, 2]) (b := !₂[0, 1, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[-1, 0, 2]) (b := !₂[0, 1, 2]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
    · exact mid_mem_truncOct (a := !₂[0, 1, 2]) (b := !₂[0, 2, 1]) (by norm_num [toPts]) (by norm_num [toPts])
        (by ext i; fin_cases i <;> simp <;> norm_num)
  · intro v hv
    rw [orbitCone_vtx24]
    simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> refine ⟨?_, ?_, ?_⟩ <;> simp <;> norm_num

#print axioms area3_6XII
#print axioms orbitCone_vtx24
#print axioms goldberg6XII_subset
end GoldbergRevisited
