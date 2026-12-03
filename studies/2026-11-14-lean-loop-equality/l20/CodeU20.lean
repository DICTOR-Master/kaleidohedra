module

public import Mathlib
public import LoopEquality.CodeU

@[expose] public section

/-!
# The completeness check in chunks of both arcs

`pieceS S z₁`: the candidates of `candZ2` with first arc `z₁` and second arc in `S`. `candZ2_all_chunks`: if the
filtered tables are joins of chunks and every pair of chunks passes the class check, every candidate passes. Used at
length 20 (Data20C), where one first arc against a whole 8-edge table is too large for one kernel check.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

def pieceS (S : List (List ℤ)) (z₁ : List ℤ) : List Quad :=
  (S.flatMap (fun z₂ => z₁.flatMap (fun a =>
    (z₂.filter (fun b => kjZ a == kjZ b && kuZ a == kuZ b)).map (fun b =>
      (headPosZ z₁, ((0 : ℤ), (0 : ℤ)), headPosZ z₂ + (kxZ a - kxZ b, kyZ a - kyZ b),
        (kxZ a - kxZ b, kyZ a - kyZ b)))))).filter dist4B

theorem candZ2_all_chunks {T : ℕ → List (List ℤ)} {L : List ℕ} {n : ℕ} {codes : List ℤ}
    (F : ℕ → List (List (List ℤ)))
    (hF : ∀ i ∈ L, (T i).filter (headEndZ 0) = (F i).flatten ∧ (T (n - i)).filter (headEndZ 0) = (F (n - i)).flatten)
    (h : ∀ i ∈ L, ∀ a ∈ F i, ∀ b ∈ F (n - i), a.all (fun z₁ => (pieceS b z₁).all (okC codes)) = true) :
    (candZ2 T L n).all (okC codes) = true := by
  rw [List.all_eq_true]
  intro q hq
  unfold candZ2 at hq
  obtain ⟨hq, hd⟩ := List.mem_filter.mp hq
  obtain ⟨i, hi, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₁, hz₁, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨z₂, hz₂, hq⟩ := List.mem_flatMap.mp hq
  obtain ⟨h1, h2⟩ := hF i hi
  rw [h1] at hz₁
  rw [h2] at hz₂
  obtain ⟨a, ha, hz₁a⟩ := List.mem_flatten.mp hz₁
  obtain ⟨b, hb, hz₂b⟩ := List.mem_flatten.mp hz₂
  have hp := List.all_eq_true.mp (h i hi a ha b hb) z₁ hz₁a
  refine List.all_eq_true.mp hp q ?_
  unfold pieceS
  exact List.mem_filter.mpr ⟨List.mem_flatMap.mpr ⟨z₂, hz₂b, hq⟩, hd⟩

/-! ## Class lookup in a search tree

At length 20 the class check spends its time scanning the list of 536 codes; a balanced search tree of the same codes needs
about ten comparisons. Only soundness is needed: a code found in the tree is in its list (`ZT.mem_sound`). -/

inductive ZT where
  | lf : ZT
  | nd : ZT → ℤ → ZT → ZT

def ZT.mem : ZT → ℤ → Bool
  | .lf, _ => false
  | .nd l k r, x => if x < k then l.mem x else if k < x then r.mem x else true

def ZT.toList : ZT → List ℤ
  | .lf => []
  | .nd l k r => l.toList ++ k :: r.toList

theorem ZT.mem_sound : ∀ (t : ZT) (x : ℤ), t.mem x = true → x ∈ t.toList
  | .lf, x, h => by simp [ZT.mem] at h
  | .nd l k r, x, h => by
    simp only [ZT.mem] at h
    simp only [ZT.toList, List.mem_append, List.mem_cons]
    split_ifs at h with h1 h2
    · exact Or.inl (ZT.mem_sound l x h)
    · exact Or.inr (Or.inr (ZT.mem_sound r x h))
    · exact Or.inr (Or.inl (by omega))

/-- `okC` with the codes in a search tree. -/
def okT (t : ZT) (q : Quad) : Bool :=
  let n₁ := trQ (sc (shiftQ q)) q; let n₂ := trQ (sc (shiftQ (negQ q))) (negQ q)
  inRQ n₁ && t.mem (qcode n₁) && inRQ n₂ && t.mem (qcode n₂)

theorem okC_of_okT {t : ZT} {codes : List ℤ} (ht : ∀ x ∈ t.toList, x ∈ codes) {q : Quad} (h : okT t q = true) :
    okC codes q = true := by
  unfold okT at h; unfold okC
  simp only [Bool.and_eq_true] at h ⊢
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  refine ⟨⟨⟨h1, ?_⟩, h3⟩, ?_⟩
  · exact List.elem_iff.mpr (ht _ (ZT.mem_sound _ _ h2))
  · exact List.elem_iff.mpr (ht _ (ZT.mem_sound _ _ h4))

theorem candZ2_all_chunksT {T : ℕ → List (List ℤ)} {L : List ℕ} {n : ℕ} {codes : List ℤ} {t : ZT}
    (ht : ∀ x ∈ t.toList, x ∈ codes) (F : ℕ → List (List (List ℤ)))
    (hF : ∀ i ∈ L, (T i).filter (headEndZ 0) = (F i).flatten ∧ (T (n - i)).filter (headEndZ 0) = (F (n - i)).flatten)
    (h : ∀ i ∈ L, ∀ a ∈ F i, ∀ b ∈ F (n - i), a.all (fun z₁ => (pieceS b z₁).all (okT t)) = true) :
    (candZ2 T L n).all (okC codes) = true := by
  refine candZ2_all_chunks F hF (fun i hi a ha b hb => ?_)
  have h0 := h i hi a ha b hb
  rw [List.all_eq_true] at h0 ⊢
  intro z hz
  have hz' := h0 z hz
  rw [List.all_eq_true] at hz' ⊢
  exact fun q hq => okC_of_okT ht (hz' q hq)

end LoopEqualityProof
