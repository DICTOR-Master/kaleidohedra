module

public import KeyedStackings.Census

@[expose] public section

/-!
# Contacts in a keyed packing: across every face, the neighbour is placed by an admitted placement
-/

namespace KeyedStackings

open Matrix

/-- the open cell: the points strictly closer to the atom than to the neighbour of every face -/
def Cell.strict (c : Cell) : Set E3 := {x | ∀ f ∈ c.faces, 2 * gR f.nu.toE x < gR f.nu.toE f.nu.toE}

theorem Cell.strict_subset (c : Cell) : c.strict ⊆ c.set := fun _ hx f hf => (hx f hf).le

theorem continuous_gR_left (v : E3) : Continuous fun x : E3 => gR v x := by
  unfold gR; fun_prop

theorem Cell.isOpen_strict (c : Cell) : IsOpen c.strict := by
  have : c.strict = ⋂ f ∈ c.faces, {x | 2 * gR f.nu.toE x < gR f.nu.toE f.nu.toE} := by
    ext x; simp [Cell.strict]
  rw [this]
  exact c.faces.finite_toSet.isOpen_biInter fun f _ =>
    isOpen_lt ((continuous_gR_left _).const_mul _) continuous_const

theorem Motion.image_strict_subset (M : Motion) (c : Cell) : M '' c.strict ⊆ interior (M '' c.set) :=
  interior_maximal (Set.image_mono c.strict_subset) (M.isOpen_image c.isOpen_strict)

/-- the image of an integer point under a motion, by integer division (exact when `maps` holds) -/
def RMotion.ap (m : RMotion) (v : V3) : V3 :=
  ⟨((m.N.app v).add m.t).x / m.q, ((m.N.app v).add m.t).y / m.q, ((m.N.app v).add m.t).z / m.q⟩

/-- the witness point of a face: its centroid pulled towards the atom by one hundredth, as `Z / d` -/
def witness (g : Face) : V3 × ℕ := (V3.smul 99 (g.corners.foldl V3.add ⟨0, 0, 0⟩), 100 * g.corners.length)

/-- the point `Z / d` (units of `1/24`) lies strictly inside the cell -/
def strictIn (c : Cell) (Z : V3) (d : ℕ) : Bool :=
  c.faces.all fun φ => decide (2 * φ.nu.g Z < (d : ℤ) * φ.nu.g φ.nu)

/-- the image of the point `Z / d` under `p` lies strictly inside the cell -/
def strictInImage (A : Cell) (p : RMotion) (Z : V3) (d : ℕ) : Bool :=
  A.faces.all fun φ =>
    decide (p.q * (2 * φ.nu.g ((p.N.app Z).add (p.t.smul d)) - p.q * d * φ.nu.g φ.nu) < 0)

theorem gR_toE_smul (c : ℝ) (p q : V3) : gR p.toE (c • q.toE) = c * (p.g q : ℝ) / 1728 := by
  rw [gR_smul_right, gR_toE]; ring

theorem strictIn_spec (c : Cell) (Z : V3) (d : ℕ) (hd : 0 < d) (h : strictIn c Z d = true) :
    ((d : ℝ)⁻¹ • Z.toE) ∈ c.strict := by
  intro φ hφ
  have := (List.all_eq_true.mp h) φ hφ
  simp only [decide_eq_true_eq] at this
  have hd' : (0 : ℝ) < d := by exact_mod_cast hd
  have h' : (2 * φ.nu.g Z : ℝ) < (d : ℝ) * φ.nu.g φ.nu := by exact_mod_cast this
  rw [gR_toE_smul, gR_toE]
  rw [show 2 * ((d : ℝ)⁻¹ * (φ.nu.g Z : ℝ) / 1728) = (d : ℝ)⁻¹ * (2 * φ.nu.g Z) / 1728 by ring]
  rw [div_lt_div_iff_of_pos_right (by norm_num), inv_mul_lt_iff₀ hd']
  exact h'

theorem RMotion.toFun_smul_toE (p : RMotion) (Z : V3) (d : ℕ) (hd : 0 < d) :
    p.toFun ((d : ℝ)⁻¹ • Z.toE) = ((p.q : ℝ) * d)⁻¹ • ((p.N.app Z).add (p.t.smul d)).toE := by
  have hd' : (d : ℝ) ≠ 0 := by positivity
  rw [RMotion.toFun, mulVec_smul, M3.toM_mulVec_toE, V3.toE_add, V3.toE_smul, smul_add, smul_add, smul_smul,
    smul_smul]
  congr 1
  · rw [mul_inv]
  · congr 1; push_cast; field_simp

theorem strictInImage_spec (A : Cell) (p : RMotion) (Z : V3) (d : ℕ) (hd : 0 < d) (hq : p.q ≠ 0)
    (h : strictInImage A p Z d = true) : p.toFun ((d : ℝ)⁻¹ • Z.toE) ∈ A.strict := by
  intro φ hφ
  have := (List.all_eq_true.mp h) φ hφ
  simp only [decide_eq_true_eq] at this
  set W := (p.N.app Z).add (p.t.smul d)
  have h' : ((p.q : ℝ) * (2 * φ.nu.g W - p.q * d * φ.nu.g φ.nu)) < 0 := by exact_mod_cast this
  rw [p.toFun_smul_toE Z d hd, gR_toE_smul, gR_toE]
  have hqd : ((p.q : ℝ) * d) ≠ 0 := mul_ne_zero (by exact_mod_cast hq) (by positivity)
  have hpos : 0 < ((p.q : ℝ) * d) ^ 2 := by positivity
  have hd' : (0 : ℝ) < d := by exact_mod_cast hd
  -- multiply through by (q d)^2 > 0
  have key : ((p.q : ℝ) * d) * (2 * φ.nu.g W - (p.q : ℝ) * d * φ.nu.g φ.nu) < 0 := by
    have : ((p.q : ℝ) * d) * (2 * φ.nu.g W - (p.q : ℝ) * d * φ.nu.g φ.nu) =
        d * ((p.q : ℝ) * (2 * φ.nu.g W - p.q * d * φ.nu.g φ.nu)) := by ring
    rw [this]; exact mul_neg_of_pos_of_neg hd' h'
  rw [← sub_neg]
  have : 2 * (((p.q : ℝ) * d)⁻¹ * (φ.nu.g W : ℝ) / 1728) - (φ.nu.g φ.nu : ℝ) / 1728 =
      (((p.q : ℝ) * d) * (2 * φ.nu.g W - (p.q : ℝ) * d * φ.nu.g φ.nu)) / (((p.q : ℝ) * d) ^ 2 * 1728) := by
    field_simp
  rw [this]
  exact div_neg_of_neg_of_pos key (by positivity)

/-- The data conditions for one placement `p` of face `g` of `B` on face `f` of `A`: a motion, beyond `f` or overlapping
`A` (a witness point strictly inside both), its matching of corners read off by `corrOf`. -/
def placementOK (A B : Cell) (f g : Face) (p : RMotion) : Bool :=
  p.isG &&
    (farSide f p || (strictIn B (witness g).1 (witness g).2 && strictInImage A p (witness g).1 (witness g).2)) &&
    (List.range g.corners.length).all fun k =>
      decide (corrOf f g p k < f.corners.length) && p.maps (g.corner k) (f.corner (corrOf f g p k))

/-- The data conditions for one face `f` of `A` against the cell `B`, decided by the kernel: every face of `B` is a good
face; the corners of `f` are distinct; every listed placement passes `placementOK`, and every admitted one passes the
extra check `extra`. -/
def faceOK (A B : Cell) (extra : Cell → Cell → Face → Face → RMotion → Bool) (f : Face) : Bool :=
  B.faces.all fun g => g.ok && decide f.corners.Nodup &&
    (placementsBoth f g).all fun p =>
      placementOK A B f g p && (!(farSide f p && keyFits f g (corrOf f g p)) || extra A B f g p)

/-- the data conditions for a pair of cells -/
def pairOK (A B : Cell) (extra : Cell → Cell → Face → Face → RMotion → Bool) : Bool := A.faces.all (faceOK A B extra)

theorem pairOK_spec {A B : Cell} {extra} (h : pairOK A B extra = true) {f g : Face} (hf : f ∈ A.faces)
    (hg : g ∈ B.faces) :
    g.ok = true ∧ f.corners.Nodup ∧ (∀ p ∈ placementsBoth f g, placementOK A B f g p = true) ∧
      ∀ p ∈ admitted f g, extra A B f g p = true := by
  have := (List.all_eq_true.mp ((List.all_eq_true.mp h) f hf)) g hg
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at this
  obtain ⟨⟨hgok, hnd⟩, hall⟩ := this
  refine ⟨hgok, hnd, fun p hp => (hall p hp).1, fun p hp => ?_⟩
  simp only [admitted, placements, List.mem_filter] at hp
  have := (hall p hp.1.1).2
  rw [hp.1.2, hp.2] at this
  simpa using this

theorem List.all_of_getD {α : Type*} (l : List α) (d : α) (P : α → Bool)
    (h : ∀ k < l.length, P (l.getD k d) = true) : l.all P = true := by
  rw [List.all_eq_true]
  intro x hx
  obtain ⟨k, hk, rfl⟩ := List.getElem_of_mem hx
  have := h k hk
  rwa [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hk, Option.getD_some] at this

theorem RMotion.isG_q (p : RMotion) (h : p.isG = true) : p.q ≠ 0 := by
  simp only [RMotion.isG, Bool.and_eq_true, bne_iff_ne] at h
  exact h.1.1.1.1.1.1

/-- **Contacts.** In a keyed face-to-face packing by cells whose pairs pass `pairOK`, every face `f` of every copy `i`
is covered by a face `g` of another copy `j` placed by an admitted placement: `M j = M i ∘ p`. -/
theorem contact {ι : Type*} {τ : ι → Cell} {M : ι → Motion} (hP : KeyedPacking τ M) (cells : List Cell)
    (hτ : ∀ i, τ i ∈ cells) (extra : Cell → Cell → Face → Face → RMotion → Bool)
    (hok : ∀ A ∈ cells, ∀ B ∈ cells, pairOK A B extra = true) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, p.isG = true ∧ extra (τ i) (τ j) f g p = true ∧
      ∀ x, M j x = M i (p.toFun x) := by
  obtain ⟨j, hji, g, hg, hset⟩ := hP.faceToFace i f hf
  obtain ⟨hgok, hfnd, hall, hextra⟩ := pairOK_spec (hok _ (hτ i) _ (hτ j)) hf hg
  set R := (M i).inv.compose (M j) with hRdef
  have hR : R '' g.cornerSet = f.cornerSet := by
    rw [hRdef, Motion.image_comp, hset, Set.image_image]
    simp [Motion.inv_apply_apply]
  obtain ⟨p, hp, hRp⟩ := census R f g hR hgok hfnd
  have hpok := hall p hp
  simp only [placementOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hpok
  obtain ⟨⟨hG, hside⟩, hcorr⟩ := hpok
  have hq := p.isG_q hG
  have hMj : ∀ x, M j x = M i (p.toFun x) := by
    intro x
    rw [← hRp, hRdef, Motion.comp_apply, Motion.apply_inv_apply]
  suffices hadm : p ∈ admitted f g from ⟨j, hji, g, hg, p, hadm, hG, hextra p hadm, hMj⟩
  have hfar : farSide f p = true := by
    rcases Bool.or_eq_true_iff.mp hside with h | h
    · exact h
    · exfalso
      rw [Bool.and_eq_true] at h
      have hd : 0 < (witness g).2 := by
        simp only [Face.ok, Bool.and_eq_true, decide_eq_true_eq] at hgok
        simp only [witness]; omega
      have hz := strictIn_spec _ _ _ hd h.1
      have hz' := strictInImage_spec _ _ _ _ hd hq h.2
      set z := ((witness g).2 : ℝ)⁻¹ • (witness g).1.toE
      have h1 : M i (p.toFun z) ∈ interior (M i '' (τ i).set) := (M i).image_strict_subset _ ⟨_, hz', rfl⟩
      have h2 : M i (p.toFun z) ∈ interior (M j '' (τ j).set) := by
        rw [← hMj]; exact (M j).image_strict_subset _ ⟨_, hz, rfl⟩
      exact Set.disjoint_left.mp (hP.disjoint i j hji.symm) h1 h2
  have hkey : keyFits f g (corrOf f g p) = true := by
    apply hP.keyed i j hji.symm f hf g hg
    intro k hk
    have := hcorr k (List.mem_range.mpr hk)
    refine ⟨this.1, ?_⟩
    rw [hMj, (RMotion.maps_iff _ hq _ _).mp this.2]
  simp only [admitted, placements, List.mem_filter]
  exact ⟨⟨hp, hfar⟩, hkey⟩

end KeyedStackings
