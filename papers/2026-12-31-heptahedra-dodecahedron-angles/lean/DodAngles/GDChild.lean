import DodAngles.XBound
import DodAngles.Identity

/-! # Children: an exact split of `X(n)`

`X(n) = Σ_k (c_k − 1)` over the keys of the listed vectors (`Identity.X_eq_sum`). If a set `C` of listed triples of the
middle cones (the *children*) is such that every child shares its key with a listed triple that is no child or with a
listed vector of an axis cone, then `X(n) = #C + Σ_k (c_k − 1 − #C_k)` (`X_children`), where `C_k` are the children of
key `k`; in particular `#C ≤ X(n)`. -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

/-- The key of a listed triple of a middle cone. -/
def keyI (x : Tet × ℕ × ℕ × ℕ) : List ℕ := dirKey (lin3n x.1 x.2)

/-- The listed vectors of the axis cones. -/
noncomputable def axL (n : ℕ) : List ZV := axisG.flatMap (fun g => (sector (2 * n + 3) (presO n)).toList.map (Dod.comb g))

lemma block_full (n : ℕ) : (((fullG.flatMap (fun T => (posNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
    Multiset (List ℕ)) = ((fullG.toFinset ×ˢ posNC n).val.map keyI) := by
  have hnd := (List.nodup_append.mp CT_nodup).1
  rw [Finset.product_val, List.toFinset_val, List.dedup_eq_self.mpr hnd, ← Finset.coe_toList (posNC n),
    Multiset.coe_product, Multiset.map_coe]
  congr 1
  simp only [SProd.sprod, List.product, List.map_flatMap, List.map_map]
  rfl

lemma block_half (n : ℕ) : (((halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))).map dirKey :
    List (List ℕ)) : Multiset (List ℕ)) = ((halfG.toFinset ×ˢ (posNC n \ mirNC n)).val.map keyI) := by
  have hnd := (List.nodup_append.mp CT_nodup).2.1
  rw [Finset.product_val, List.toFinset_val, List.dedup_eq_self.mpr hnd, ← Finset.coe_toList (posNC n \ mirNC n),
    Multiset.coe_product, Multiset.map_coe]
  congr 1
  simp only [SProd.sprod, List.product, List.map_flatMap, List.map_map]
  rfl


lemma count_block (s : Finset (Tet × ℕ × ℕ × ℕ)) (k : List ℕ) :
    (s.val.map keyI).count k = (s.filter (fun x => keyI x = k)).card := by
  rw [Multiset.count_map, Finset.card_def, Finset.filter_val]
  congr 1
  exact Multiset.filter_congr (fun x _ => eq_comm)

lemma IT_disj (n : ℕ) : Disjoint (fullG.toFinset ×ˢ posNC n) (halfG.toFinset ×ˢ (posNC n \ mirNC n)) := by
  have hnd := List.nodup_append.mp CT_nodup
  rw [Finset.disjoint_left]
  intro x h1 h2
  exact hnd.2.2 _ (List.mem_toFinset.mp (mem_product.mp h1).1) _ (List.mem_toFinset.mp (mem_product.mp h2).1) rfl

/-- The count of a key is at least its count among the listed triples plus its count among the axis vectors. -/
lemma count_ge (n : ℕ) (k : List ℕ) :
    ((IT n).filter (fun x => keyI x = k)).card + (((axL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k ≤
      (keysM n).count k := by
  have hIT : ((IT n).filter (fun x => keyI x = k)).card =
      ((fullG.toFinset ×ˢ posNC n).filter (fun x => keyI x = k)).card +
      ((halfG.toFinset ×ˢ (posNC n \ mirNC n)).filter (fun x => keyI x = k)).card := by
    unfold IT
    rw [filter_union, card_union_of_disjoint (disjoint_filter_filter (IT_disj n))]
  have hk : keysM n = (((axL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)) +
      (((bdG ++ edgeG ++ regG.flatMap (fun g => (wallSec n).toList.map (Dod.comb g)) ++
        midG.flatMap (fun g => ((wallSec n).erase (1, 1)).toList.map (Dod.comb g))).map dirKey : List (List ℕ)) :
        Multiset (List ℕ)) +
      (((fullG.flatMap (fun T => (posNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
        Multiset (List ℕ)) +
      (((halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
        Multiset (List ℕ)) := by
    unfold keysM covL axL
    simp only [List.map_append, Multiset.coe_add, List.append_assoc]
  rw [hk, Multiset.count_add, Multiset.count_add, Multiset.count_add, block_full, block_half, count_block,
    count_block, hIT]
  omega

/-- **The children split of `X(n)`.** -/
theorem X_children (n : ℕ) (C : Finset (Tet × ℕ × ℕ × ℕ)) (hC : C ⊆ IT n)
    (hw : ∀ c ∈ C, (∃ w ∈ IT n, w ∉ C ∧ keyI w = keyI c) ∨ keyI c ∈ (axL n).map dirKey) :
    X n = C.card + ∑ k ∈ (keysM n).toFinset, ((keysM n).count k - 1 - (C.filter (fun x => keyI x = k)).card) := by
  classical
  have hle : ∀ k ∈ (keysM n).toFinset, (C.filter (fun x => keyI x = k)).card ≤ (keysM n).count k - 1 := by
    intro k hk
    have h1 := Multiset.count_pos.mpr (Multiset.mem_toFinset.mp hk)
    by_cases h0 : (C.filter (fun x => keyI x = k)).card = 0
    · omega
    obtain ⟨c, hc⟩ := Finset.card_pos.mp (Nat.pos_of_ne_zero h0)
    obtain ⟨hcC, hck⟩ := mem_filter.mp hc
    have hsub : C.filter (fun x => keyI x = k) ⊆ (IT n).filter (fun x => keyI x = k) :=
      fun x hx => mem_filter.mpr ⟨hC (mem_filter.mp hx).1, (mem_filter.mp hx).2⟩
    have hge := count_ge n k
    rcases hw c hcC with ⟨w, hwI, hwC, hwk⟩ | hax
    · have hss : insert w (C.filter (fun x => keyI x = k)) ⊆ (IT n).filter (fun x => keyI x = k) := by
        intro x hx
        rcases mem_insert.mp hx with rfl | hx
        · exact mem_filter.mpr ⟨hwI, hwk.trans hck⟩
        · exact hsub hx
      have := card_le_card hss
      rw [card_insert_of_notMem (fun h => hwC (mem_filter.mp h).1)] at this
      omega
    · have : 1 ≤ (((axL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k := by
        rw [← hck]; exact Multiset.count_pos.mpr (Multiset.mem_coe.mpr hax)
      have := card_le_card hsub
      omega
  have hcard : C.card = ∑ k ∈ (keysM n).toFinset, (C.filter (fun x => keyI x = k)).card := by
    refine card_eq_sum_card_fiberwise (fun x hx => ?_)
    have hI := hC hx
    have := count_ge n (keyI x)
    have hpos : 0 < ((IT n).filter (fun y => keyI y = keyI x)).card := card_pos.mpr ⟨x, mem_filter.mpr ⟨hI, rfl⟩⟩
    exact Multiset.mem_toFinset.mpr (Multiset.count_pos.mp (by omega))
  rw [X_eq_sum, hcard, ← sum_add_distrib]
  exact sum_congr rfl (fun k hk => by have := hle k hk; omega)

/-- **`#C ≤ X(n)`.** -/
theorem card_le_X (n : ℕ) (C : Finset (Tet × ℕ × ℕ × ℕ)) (hC : C ⊆ IT n)
    (hw : ∀ c ∈ C, (∃ w ∈ IT n, w ∉ C ∧ keyI w = keyI c) ∨ keyI c ∈ (axL n).map dirKey) : C.card ≤ X n := by
  rw [X_children n C hC hw]; omega

end DodAngles.GDec
