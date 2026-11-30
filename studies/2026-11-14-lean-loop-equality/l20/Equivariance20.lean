module

public import Mathlib
public import LoopEquality.Symmetry20
public import LoopEquality.ArcCounts
public import LoopEquality.Weighted

@[expose] public section

/-!
# The arc lists and counts move with the symmetries (length 20, milestone 2)

A *symmetry* `g` of the far side of bilayer `k` from the stacking `τ` to `τ'` is a bijection of atoms that sends
`upA k p` to `upA k (f p)`, keeps farness and carries the bonds of `τ` to those of `τ'` (`IsSym`). Then far paths go
to far paths (`farPaths_map`) and the arc lists agree up to order (`arcList_perm`). The rotation and the mirror are
symmetries from `τ` to itself, the half-turn from `τ` to the negated stacking (`isSym_rot`, `isSym_mir`, `isSym_neg`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof.Sym20

/-- A symmetry of the far side of bilayer `k`, from `τ` to `τ'`, acting on planar points by `f`. -/
structure IsSym (τ τ' : ℤ → ZMod 3) (k : ℤ) (f : ℤ × ℤ → ℤ × ℤ) (g : Atom → Atom) : Prop where
  inj : Function.Injective g
  surj : Function.Surjective g
  up : ∀ p, g (upA k p) = upA k (f p)
  far : ∀ x, IsFar k (g x) ↔ IsFar k x
  bond : ∀ v w, Bond τ' (g v) (g w) ↔ Bond τ v w

variable {τ τ' : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} {g : Atom → Atom}

theorem bondChain_map (h : IsSym τ τ' k f g) : ∀ l : List Atom, BondChain τ' (l.map g) ↔ BondChain τ l
  | [] => Iff.rfl
  | [_] => Iff.rfl
  | x :: y :: t => by
    simp only [List.map_cons, bondChain_cons2, h.bond]
    rw [← List.map_cons, bondChain_map h (y :: t)]

theorem farPaths_map (h : IsSym τ τ' k f g) (a b : ℤ × ℤ) (i : ℕ) (l : List Atom) :
    l.map g ∈ FarPaths τ' k (f a) (f b) i ↔ l ∈ FarPaths τ k a b i := by
  have hs : ∀ p : ℤ × ℤ, ∀ o : Option Atom, o.map g = some (upA k (f p)) ↔ o = some (upA k p) := by
    intro p o; rw [← h.up p]; cases o <;> simp [h.inj.eq_iff]
  simp only [FarPaths, Set.mem_ofPred_eq, List.head?_map, List.getLast?_map, hs, List.nodup_map_iff h.inj,
    List.length_map, List.forall_mem_map, h.far]
  rw [← bondChain_iff_edges, ← bondChain_iff_edges, bondChain_map h]

/-- **The arc lists agree up to order.** -/
theorem arcList_perm (h : IsSym τ τ' k f g) (a b : ℤ × ℤ) (i : ℕ) :
    (arcList τ' k (f a) (f b) i).Perm ((arcList τ k a b i).map (List.map g)) := by
  have hinj : Function.Injective (List.map g) := List.map_injective_iff.mpr h.inj
  rw [List.perm_ext_iff_of_nodup (arcList_nodup _ _ _ _ _) ((arcList_nodup _ _ _ _ _).map hinj)]
  intro l'
  simp only [List.mem_map, mem_arcList]
  constructor
  · intro hl'
    obtain ⟨l, rfl⟩ : ∃ l, l.map g = l' := ⟨l'.map (Function.surjInv h.surj), by
      rw [List.map_map]; conv_rhs => rw [← List.map_id l']
      exact List.map_congr_left fun x _ => Function.surjInv_eq h.surj x⟩
    exact ⟨l, (farPaths_map h a b i l).mp hl', rfl⟩
  · rintro ⟨l, hl, rfl⟩; exact (farPaths_map h a b i l).mpr hl

theorem isFar_liftA (φ : ℤ × ℤ → ℤ × ℤ) (x : Atom) : IsFar k (liftA φ x) ↔ IsFar k x := Iff.rfl

lemma rotP_surj : Function.Surjective rotP := fun p => ⟨rotP (rotP p), rotP_rotP_rotP p⟩
lemma liftA_surjective {φ : ℤ × ℤ → ℤ × ℤ} (hφ : Function.Surjective φ) : Function.Surjective (liftA φ) := by
  rintro ⟨k, p, u⟩; obtain ⟨q, rfl⟩ := hφ p; exact ⟨(k, q, u), rfl⟩

theorem isSym_rot {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) : IsSym σ σ k rotP (liftA rotP) :=
  ⟨liftA_injective rotP_injective, liftA_surjective rotP_surj, fun _ => rfl, isFar_liftA rotP,
    fun _ _ => bond_rot hσ⟩
theorem isSym_mir {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) : IsSym σ σ k mirP (liftA mirP) :=
  ⟨liftA_injective mirP_injective, liftA_surjective (fun p => ⟨mirP p, rfl⟩), fun _ => rfl, isFar_liftA mirP,
    fun _ _ => bond_mir hσ⟩
theorem isSym_neg {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) : IsSym σ (negS σ) k negP (liftA negP) :=
  ⟨liftA_injective negP_injective, liftA_surjective (fun p => ⟨-p, neg_neg p⟩), fun _ => rfl, isFar_liftA negP,
    fun _ _ => bond_neg hσ⟩

lemma product_map_map20 {α β : Type*} (M : α → β) (A B : List α) :
    (A.map M).product (B.map M) = (A.product B).map (Prod.map M M) := by
  simp only [List.product, List.flatMap_map, List.map_flatMap, List.map_map]
  rfl

lemma disjB_map (hg : Function.Injective g) (l₁ l₂ : List Atom) : disjB (l₁.map g) (l₂.map g) = disjB l₁ l₂ := by
  simp only [disjB, List.all_map]
  congr 1; funext w; simp [Function.comp, List.mem_map, hg.eq_iff]

/-- **Meeting counts are equal.** -/
theorem meetCountL_sym (h : IsSym τ τ' k f g) (a b c d : ℤ × ℤ) (s : ℕ) :
    meetCountL τ' k (f a) (f b) (f c) (f d) s = meetCountL τ k a b c d s := by
  unfold meetCountL
  refine Finset.sum_congr rfl fun i _ => ?_
  congr 1
  change (List.filter _ (List.product _ _)).length = (List.filter _ (List.product _ _)).length
  rw [(((arcList_perm h a b i).product (arcList_perm h c d (s - i))).filter _).length_eq, product_map_map20,
    List.filter_map, List.length_map]
  congr 2; funext x; simp [Function.comp, Prod.map, disjB_map h.inj]

/-- `g` keeps the kinds of atoms used in the root weights. -/
def KeepsType (g : Atom → Atom) : Prop := ∀ w y : Atom, typB (g w) (g y) = typB w y

/-- **Root weights are equal.** -/
theorem wRootL_sym (h : IsSym τ τ' k f g) (ht : KeepsType g) (a b c d : ℤ × ℤ) (s : ℕ) (w : Atom) :
    wRootL τ' k (f a) (f b) (f c) (f d) s (g w) = wRootL τ k a b c d s w := by
  unfold wRootL
  refine Finset.sum_congr rfl fun i _ => ?_
  change (List.map _ (List.filter _ (List.product _ _))).sum = (List.map _ (List.filter _ (List.product _ _))).sum
  rw [((((arcList_perm h a b i).product (arcList_perm h c d (s - i))).filter _).map _).sum_eq, product_map_map20,
    List.filter_map, List.map_map]
  congr 1
  rw [show (fun x : List Atom × List Atom => (disjB x.1 x.2)) ∘ Prod.map (List.map g) (List.map g) =
      fun x => disjB x.1 x.2 by funext x; simp [Function.comp, Prod.map, disjB_map h.inj]]
  congr 1; funext x
  simp only [Function.comp, Prod.map, ← List.map_append, List.countP_map]
  congr 2; funext y; exact ht w y

lemma keepsType_rot : KeepsType (liftA rotP) := by
  rintro ⟨k, ⟨w1, w2⟩, u⟩ ⟨k', ⟨y1, y2⟩, u'⟩
  simp only [typB, liftA, rotP]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩
lemma keepsType_mir : KeepsType (liftA mirP) := by
  rintro ⟨k, ⟨w1, w2⟩, u⟩ ⟨k', ⟨y1, y2⟩, u'⟩
  simp only [typB, liftA, mirP]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, h4⟩, h3⟩
lemma keepsType_neg : KeepsType (liftA negP) := by
  rintro ⟨k, ⟨w1, w2⟩, u⟩ ⟨k', ⟨y1, y2⟩, u'⟩
  simp only [typB, liftA, negP, Prod.fst_neg, Prod.snd_neg]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩

end LoopEqualityProof.Sym20
