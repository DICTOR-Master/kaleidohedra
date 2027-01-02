import DodAngles.GDPlaneP

/-! # The children of the 36 positions: `X(n) = 12A(n) + 12B(n) + 12·#Lfin(n) + R′(n)`, `R′ ≥ 0` -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

lemma card_foldr {α : Type*} [DecidableEq α] (L : List (Finset α)) (h : L.Pairwise Disjoint) :
    (L.foldr (· ∪ ·) ∅).card = (L.map Finset.card).sum := by
  induction L with
  | nil => simp
  | cons s L ih =>
    rw [List.pairwise_cons] at h
    have hd : Disjoint s (L.foldr (· ∪ ·) ∅) := by
      clear ih
      induction L with
      | nil => simp
      | cons u L ih2 =>
        simp only [List.foldr_cons]
        rw [Finset.disjoint_union_right]
        exact ⟨h.1 u List.mem_cons_self, ih2 ⟨fun v hv => h.1 v (List.mem_cons_of_mem _ hv), (List.pairwise_cons.mp h.2).2⟩⟩
    simp only [List.foldr_cons, List.map_cons, List.sum_cons]
    rw [card_union_of_disjoint hd, ih h.2]

lemma mem_foldr {α : Type*} [DecidableEq α] (L : List (Finset α)) (x : α) :
    x ∈ L.foldr (· ∪ ·) ∅ ↔ ∃ s ∈ L, x ∈ s := by
  induction L with
  | nil => simp
  | cons s L ih => simp [ih]

/-- The image sets of the 36 positions. -/
noncomputable def childSets (n : ℕ) : List (Finset (Tet × ℕ × ℕ × ℕ)) :=
  linPs.map (fun P => (Afin P.isB n).image (P.child n)) ++ planePs.map (fun Q => (Lfin n).image (Q.child n))

/-- The children. -/
noncomputable def Cset (n : ℕ) : Finset (Tet × ℕ × ℕ × ℕ) := (childSets n).foldr (· ∪ ·) ∅

lemma lin_tag (P : LinP) {n : ℕ} (hn : 1 ≤ n) {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ (Afin P.isB n).image (P.child n)) :
    x.1 = P.H ∧ (x.2.1 < x.2.2.2 ↔ P.sin = true) := by
  obtain ⟨t, ht, rfl⟩ := mem_image.mp hx
  obtain ⟨k, hk, hr, -⟩ := rep_src hn P.sin ht
  obtain ⟨-, ⟨-, -, hcb, -⟩, -, -⟩ := mem_filter.mp ht
  refine ⟨rfl, ?_⟩
  simp only [LinP.child, hr, sw01, kmul]
  cases P.sin <;> simp only [pm, sw23, Bool.false_eq_true, if_true, if_false, iff_true, iff_false, not_lt]
  · exact Nat.mul_le_mul_left _ hcb.le
  · exact Nat.mul_lt_mul_of_pos_left hcb hk

lemma plane_tag (Q : PlaneP) {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ (Lfin n).image (Q.child n)) : x.1 = Q.D := by
  obtain ⟨t, -, rfl⟩ := mem_image.mp hx
  rfl

lemma lin_distinct : linPs.Pairwise (fun P Q => P.H ≠ Q.H ∨ P.sin ≠ Q.sin) := by decide +kernel
lemma lin_plane_distinct : ∀ P ∈ linPs, ∀ Q ∈ planePs, P.H ≠ Q.D := by decide +kernel
lemma plane_distinct : planePs.Pairwise (fun Q Q' => Q.D ≠ Q'.D) := by decide +kernel

lemma childSets_disj {n : ℕ} (hn : 1 ≤ n) : (childSets n).Pairwise Disjoint := by
  unfold childSets
  rw [List.pairwise_append, List.pairwise_map, List.pairwise_map]
  refine ⟨lin_distinct.imp_of_mem (fun {P Q} _ _ h => ?_), plane_distinct.imp_of_mem (fun {Q Q'} _ _ h => ?_), ?_⟩
  · rw [Finset.disjoint_left]
    intro x h1 h2
    obtain ⟨a1, b1⟩ := lin_tag P hn h1
    obtain ⟨a2, b2⟩ := lin_tag Q hn h2
    rcases h with h | h
    · exact h (a1.symm.trans a2)
    · apply h; cases hP : P.sin <;> cases hQ : Q.sin <;> simp_all
  · rw [Finset.disjoint_left]
    intro x h1 h2
    exact h ((plane_tag Q h1).symm.trans (plane_tag Q' h2))
  · intro s hs u hu
    obtain ⟨P, hP, rfl⟩ := List.mem_map.mp hs
    obtain ⟨Q, hQ, rfl⟩ := List.mem_map.mp hu
    rw [Finset.disjoint_left]
    intro x h1 h2
    exact lin_plane_distinct P hP Q hQ ((lin_tag P hn h1).1.symm.trans (plane_tag Q h2))

lemma isB_list : linPs.map LinP.isB =
    [false, false, false, false, true, true, true, true, false, false, true, true, true, true, false, false,
     true, true, false, false, false, false, true, true] := by decide +kernel


lemma planePs_length : planePs.length = 12 := rfl

theorem card_Cset {n : ℕ} (hn : 1 ≤ n) :
    (Cset n).card = 12 * AnDef.Acnt n + 12 * BnDef.Bcnt n + 12 * (Lfin n).card := by
  rw [Cset, card_foldr _ (childSets_disj hn), childSets, List.map_append, List.sum_append, List.map_map, List.map_map]
  have h1 : (linPs.map (Finset.card ∘ fun P => (Afin P.isB n).image (P.child n))) =
      (linPs.map LinP.isB).map (fun b => (Afin b n).card) := by
    rw [List.map_map]
    exact List.map_congr_left (fun P _ => card_image_of_injOn (P.inj hn))
  have h2 : (planePs.map (Finset.card ∘ fun Q => (Lfin n).image (Q.child n))) = planePs.map (fun _ => (Lfin n).card) :=
    List.map_congr_left (fun Q _ => card_image_of_injOn (Q.inj hn))
  rw [h1, h2, isB_list, List.map_const', planePs_length, List.sum_replicate, Acnt_eq, Bcnt_eq]
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, smul_eq_mul]
  ring

lemma Cset_mem {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ Cset n) :
    (∃ P ∈ linPs, ∃ t ∈ Afin P.isB n, x = P.child n t) ∨ (∃ Q ∈ planePs, ∃ ab ∈ Lfin n, x = Q.child n ab) := by
  obtain ⟨s, hs, hxs⟩ := (mem_foldr _ x).mp hx
  rcases List.mem_append.mp hs with hs | hs
  · obtain ⟨P, hP, rfl⟩ := List.mem_map.mp hs
    obtain ⟨t, ht, rfl⟩ := mem_image.mp hxs
    exact Or.inl ⟨P, hP, t, ht, rfl⟩
  · obtain ⟨Q, hQ, rfl⟩ := List.mem_map.mp hs
    obtain ⟨ab, hab, rfl⟩ := mem_image.mp hxs
    exact Or.inr ⟨Q, hQ, ab, hab, rfl⟩

lemma IT_of_half {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (h : x ∈ halfG.toFinset ×ˢ (posNC n \ mirNC n)) : x ∈ IT n := by
  unfold IT; exact mem_union_right _ h

lemma IT_of_full {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (h : x ∈ fullG.toFinset ×ˢ posNC n) : x ∈ IT n := by
  unfold IT; exact mem_union_left _ h

theorem Cset_sub {n : ℕ} (hn : 1 ≤ n) : Cset n ⊆ IT n := by
  intro x hx
  rcases Cset_mem hx with ⟨P, -, t, ht, rfl⟩ | ⟨Q, -, ab, hab, rfl⟩
  · exact IT_of_half (P.facts hn ht).1
  · exact IT_of_full (Q.facts hn hab).1

theorem Cset_wit {n : ℕ} (hn : 1 ≤ n) : ∀ c ∈ Cset n,
    (∃ w ∈ IT n, w ∉ Cset n ∧ keyI w = keyI c) ∨ keyI c ∈ (axL n).map dirKey := by
  intro c hc
  rcases Cset_mem hc with ⟨P, -, t, ht, rfl⟩ | ⟨Q, -, ab, hab, rfl⟩
  · obtain ⟨-, hwf, hkey⟩ := P.facts hn ht
    by_cases hw : P.wit n t ∈ Cset n
    · rcases Cset_mem hw with ⟨P', -, t', ht', he⟩ | ⟨Q, -, ab, hab, he⟩
      · exfalso
        have h1 := (P'.facts hn ht').1
        rw [← he] at h1
        exact Finset.disjoint_left.mp (IT_disj n) hwf h1
      · right
        rw [hkey, he]
        exact (Q.facts hn hab).2
    · exact Or.inl ⟨_, IT_of_full hwf, hw, hkey.symm⟩
  · exact Or.inr (Q.facts hn hab).2

/-- The remainder after the designated links. -/
noncomputable def Rc (n : ℕ) : ℕ :=
  ∑ k ∈ (keysM n).toFinset, ((keysM n).count k - 1 - ((Cset n).filter (fun x => keyI x = k)).card)

/-- **The split of `X(n)`:** `X(n) = 12A(n) + 12B(n) + 12·#Lfin(n) + R′(n)`. -/
theorem X_split {n : ℕ} (hn : 1 ≤ n) :
    X n = 12 * AnDef.Acnt n + 12 * BnDef.Bcnt n + 12 * (Lfin n).card + Rc n := by
  rw [X_children n (Cset n) (Cset_sub hn) (Cset_wit hn), card_Cset hn]
  rfl

theorem X_ge_links {n : ℕ} (hn : 1 ≤ n) : 12 * AnDef.Acnt n + 12 * BnDef.Bcnt n + 12 * (Lfin n).card ≤ X n := by
  rw [X_split hn]; omega

end DodAngles.GDec
