module

public import Mathlib
public import LoopEquality.Final16

@[expose] public section

/-!
# Tables of far arcs

The far arcs from a lattice translate of the origin are the translates of the arcs from the origin: the enumerator `ext`
commutes with translation by a lattice vector (`ext_posA`). So one enumeration from the origin, checked once by the
kernel, serves every start point; atoms are compared by an integer key, injective on a box (`keyZ_inj`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

theorem posA_injective (t : ℤ × ℤ) : Function.Injective (posA t) := fun x y h => by
  have := congrArg (posA (-t)) h; rwa [posA_posA, posA_posA] at this

theorem cand_posA (t : ℤ × ℤ) (w : Atom) : cand (posA t w) = (cand w).map (posA t) := by
  obtain ⟨j, p, u⟩ := w
  simp only [cand, posA, List.map_cons, List.map_append, List.map_map]
  refine congrArg₂ _ rfl (congrArg₂ _ ?_ ?_) <;> apply List.map_congr_left <;> intro d _ <;>
    simp only [Function.comp_apply, posA] <;> exact Prod.ext rfl (Prod.ext (by abel_nf) rfl)

theorem bond_posA_iff {σ : ℤ → ZMod 3} {t : ℤ × ℤ} (ht : GoodVec t) {a b : Atom} :
    Bond σ (posA t a) (posA t b) ↔ Bond σ a b := by
  constructor
  · intro h
    have := bond_posA (s := 0) ⟨(goodVec_neg ht).1, (goodVec_neg ht).2⟩ h
    simpa [posA_posA] using this
  · intro h
    have := bond_posA (s := 0) ⟨ht.1, ht.2⟩ h
    simpa using this

theorem nbrs_posA {σ : ℤ → ZMod 3} {t : ℤ × ℤ} (ht : GoodVec t) (w : Atom) :
    nbrs σ (posA t w) = (nbrs σ w).map (posA t) := by
  unfold nbrs
  rw [cand_posA, List.filter_map]
  congr 1
  apply List.filter_congr
  intro x _
  simp only [Function.comp_apply, decide_eq_decide]
  exact bond_posA_iff ht

theorem isFar_posA {k : ℤ} (t : ℤ × ℤ) (x : Atom) : IsFar k (posA t x) ↔ IsFar k x := Iff.rfl

theorem ext_posA {σ : ℤ → ZMod 3} {k : ℤ} {t : ℤ × ℤ} (ht : GoodVec t) :
    ∀ (n : ℕ) (p : List Atom), ext σ k n (p.map (posA t)) = (ext σ k n p).map (List.map (posA t))
  | 0, p => by simp [ext]
  | n + 1, [] => by simp [ext]
  | n + 1, h :: r => by
    simp only [List.map_cons, ext, nbrs_posA ht, List.flatMap_map, List.map_flatMap]
    congr 1; funext x
    have hm : posA t x ∉ posA t h :: r.map (posA t) ↔ x ∉ h :: r := by
      rw [← List.map_cons, List.mem_map_of_injective (posA_injective t)]
    by_cases hc : IsFar k x ∧ x ∉ h :: r
    · have h1 : IsFar k (posA t x) ∧ posA t x ∉ posA t h :: r.map (posA t) := ⟨(isFar_posA t x).mpr hc.1, hm.mpr hc.2⟩
      simp only [h1, hc, ↓reduceIte]
      have := ext_posA (σ := σ) (k := k) ht n (x :: h :: r)
      simpa using this
    · have h1 : ¬ (IsFar k (posA t x) ∧ posA t x ∉ posA t h :: r.map (posA t)) :=
        fun h2 => hc ⟨(isFar_posA t x).mp h2.1, hm.mp h2.2⟩
      simp only [h1, hc, ↓reduceIte]
      rfl

/-! ## Integer keys -/

/-- The integer key of an atom; translation by `t` adds `1024 t.1 + 2 t.2` (`keyZ_posA`). -/
def keyZ (a : Atom) : ℤ := ((a.1 * 512 + a.2.1.1) * 512 + a.2.1.2) * 2 + ((a.2.2 : ℕ) : ℤ)

/-- Planar coordinates of absolute value at most 200. -/
def InBox (a : Atom) : Prop := |a.2.1.1| ≤ 200 ∧ |a.2.1.2| ≤ 200

instance (a : Atom) : Decidable (InBox a) := by unfold InBox; infer_instance

theorem keyZ_posA (t : ℤ × ℤ) (a : Atom) : keyZ (posA t a) = keyZ a + 1024 * t.1 + 2 * t.2 := by
  obtain ⟨j, ⟨x, y⟩, u⟩ := a; simp only [keyZ, posA, Prod.fst_add, Prod.snd_add]; ring

theorem keyZ_inj {a b : Atom} (ha : InBox a) (hb : InBox b) (h : keyZ a = keyZ b) : a = b := by
  obtain ⟨j, ⟨x, y⟩, u⟩ := a
  obtain ⟨j₂, ⟨x₂, y₂⟩, u₂⟩ := b
  unfold InBox at ha hb; unfold keyZ at h
  simp only [abs_le] at ha hb h
  have hu := u.isLt; have hu₂ := u₂.isLt
  have e1 : (u : ℕ) = (u₂ : ℕ) := by omega
  have e2 : y = y₂ := by omega
  have e3 : x = x₂ := by omega
  have e4 : j = j₂ := by omega
  subst e2 e3 e4; rw [Fin.ext e1]

/-- Disjointness of two key lists. -/
def disjZ (l₁ l₂ : List ℤ) : Bool := l₁.all (fun w => !(l₂.contains w))

theorem disjZ_iff {l₁ l₂ : List ℤ} : disjZ l₁ l₂ = true ↔ ∀ w ∈ l₁, w ∉ l₂ := by
  simp [disjZ]

theorem disjB_eq_disjZ {l₁ l₂ : List Atom} (h₁ : ∀ w ∈ l₁, InBox w) (h₂ : ∀ w ∈ l₂, InBox w) :
    disjB l₁ l₂ = disjZ (l₁.map keyZ) (l₂.map keyZ) := by
  rw [Bool.eq_iff_iff, disjB_iff, disjZ_iff]
  constructor
  · intro h z hz hz₂
    obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hz
    obtain ⟨w₂, hw₂, he⟩ := List.mem_map.mp hz₂
    exact h w hw (keyZ_inj (h₂ w₂ hw₂) (h₁ w hw) he ▸ hw₂)
  · intro h w hw hw₂
    exact h (keyZ w) (List.mem_map_of_mem hw) (List.mem_map_of_mem hw₂)

/-! ## Arc lists and far counts from tables -/

/-- Planar point with both coordinates of absolute value at most `r`. -/
def SmallP (r : ℤ) (p : ℤ × ℤ) : Prop := |p.1| ≤ r ∧ |p.2| ≤ r

instance (r : ℤ) (p : ℤ × ℤ) : Decidable (SmallP r p) := by unfold SmallP; infer_instance

/-- The key of the shift by `b`. -/
def shZ (b : ℤ × ℤ) (z : ℤ) : ℤ := z + 1024 * b.1 + 2 * b.2

/-- The arcs from `b` to `a` (as key lists), read from the table `T` of all extensions from the origin. -/
def arcsZ (k : ℤ) (T : List (List ℤ)) (a b : ℤ × ℤ) : List (List ℤ) :=
  (T.filter (fun l => l.head? == some (keyZ (upA k (a - b))))).map (List.map (shZ b))

theorem upA_posA (k : ℤ) (p b : ℤ × ℤ) : posA b (upA k p) = upA k (p + b) := rfl

theorem arcList_posA {τ : ℤ → ZMod 3} {k : ℤ} {a b : ℤ × ℤ} (hb : GoodVec b) (i : ℕ) :
    arcList τ k a b i = ((ext τ k i [upA k (0, 0)]).filter (fun l => l.head? == some (upA k (a - b)))).map
      (List.map (posA b)) := by
  have h0 : [upA k b] = [upA k (0, 0)].map (posA b) := by
    rw [List.map_singleton, upA_posA]; congr 2; ext <;> simp
  unfold arcList
  rw [h0, ext_posA hb, List.filter_map]
  congr 1
  apply List.filter_congr
  intro l _
  simp only [Function.comp_apply, List.head?_map]
  cases l.head? with
  | none => rfl
  | some w =>
    simp only [Option.map_some]
    rw [Bool.eq_iff_iff]; simp only [beq_iff_eq, Option.some.injEq]
    constructor
    · intro h; apply posA_injective b; rw [h, upA_posA, sub_add_cancel]
    · intro h; rw [h, upA_posA, sub_add_cancel]

theorem arcList_keys {τ : ℤ → ZMod 3} {k : ℤ} {a b : ℤ × ℤ} {i : ℕ} {T : List (List ℤ)} (hb : GoodVec b)
    (hab : SmallP 100 (a - b)) (hT : (ext τ k i [upA k (0, 0)]).map (List.map keyZ) = T)
    (hN : ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ w ∈ l, InBox w) :
    (arcList τ k a b i).map (List.map keyZ) = arcsZ k T a b := by
  rw [arcList_posA hb, ← hT]
  unfold arcsZ
  rw [List.map_map, List.filter_map, List.map_map]
  have hf : (ext τ k i [upA k (0, 0)]).filter (fun l => l.head? == some (upA k (a - b))) =
      (ext τ k i [upA k (0, 0)]).filter
        ((fun l => l.head? == some (keyZ (upA k (a - b)))) ∘ List.map keyZ) := by
    apply List.filter_congr
    intro l hl
    simp only [Function.comp_apply, List.head?_map]
    cases hh : l.head? with
    | none => rfl
    | some w =>
      have hw : InBox w := hN l hl w (List.mem_of_mem_head? hh)
      have hu : InBox (upA k (a - b)) := by
        unfold InBox upA; exact ⟨by linarith [hab.1], by linarith [hab.2]⟩
      simp only [Option.map_some]
      rw [Bool.eq_iff_iff]; simp only [beq_iff_eq, Option.some.injEq]
      exact ⟨fun h => h ▸ rfl, fun h => keyZ_inj hw hu h⟩
  rw [hf]
  apply List.map_congr_left
  intro l _
  simp only [Function.comp_apply, List.map_map]
  apply List.map_congr_left; intro w _; simp [shZ, keyZ_posA]

/-! ## Meeting counts from tables -/

theorem product_map_map {α β γ δ : Type*} (L₁ : List α) (L₂ : List β) (f : α → γ) (g : β → δ) :
    (L₁.map f) ×ˢ (L₂.map g) = (L₁ ×ˢ L₂).map (Prod.map f g) := by
  simp only [SProd.sprod, List.product, List.flatMap_map, List.map_flatMap, List.map_map]
  rfl

theorem count_pairs_key (L₁ L₂ : List (List Atom)) (h₁ : ∀ l ∈ L₁, ∀ w ∈ l, InBox w)
    (h₂ : ∀ l ∈ L₂, ∀ w ∈ l, InBox w) :
    ((L₁ ×ˢ L₂).filter (fun x => !disjB x.1 x.2)).length =
      (((L₁.map (List.map keyZ)) ×ˢ (L₂.map (List.map keyZ))).filter (fun x => !disjZ x.1 x.2)).length := by
  rw [product_map_map, List.filter_map, List.length_map]
  congr 1
  apply List.filter_congr
  rintro ⟨x, y⟩ hxy
  rw [List.mem_product] at hxy
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  rw [disjB_eq_disjZ (h₁ x hxy.1) (h₂ y hxy.2)]

/-- The far meeting count of `meet4`, read from the tables `T 2`, `T 4`. -/
def meetZ (k : ℤ) (T : ℕ → List (List ℤ)) (a b c d : ℤ × ℤ) : ℤ :=
  ([2, 4].map (fun i => ((((arcsZ k (T i) a b) ×ˢ (arcsZ k (T (6 - i)) c d)).filter
    (fun x => !disjZ x.1 x.2)).length : ℤ))).sum

theorem arcList_inBox {τ : ℤ → ZMod 3} {k : ℤ} {a b : ℤ × ℤ} {i : ℕ} (hb : GoodVec b) (hbS : SmallP 100 b)
    (hN : ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1) :
    ∀ l ∈ arcList τ k a b i, ∀ w ∈ l, InBox w := by
  intro l hl w hw
  rw [arcList_posA hb] at hl
  obtain ⟨l₀, hl₀, rfl⟩ := List.mem_map.mp hl
  obtain ⟨w₀, hw₀, rfl⟩ := List.mem_map.mp hw
  have h := hN l₀ (List.mem_filter.mp hl₀).1 w₀ hw₀
  unfold InBox posA; unfold SmallP at h hbS
  simp only [Prod.fst_add, Prod.snd_add]
  have h1 := abs_le.mp h.1; have h2 := abs_le.mp h.2
  have h3 := abs_le.mp hbS.1; have h4 := abs_le.mp hbS.2
  exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩

theorem meet4_eq_meetZ {τ : ℤ → ZMod 3} {k : ℤ} {a b c d : ℤ × ℤ} {T : ℕ → List (List ℤ)}
    (hb : GoodVec b) (hd : GoodVec d) (hbS : SmallP 100 b) (hdS : SmallP 100 d)
    (hab : SmallP 100 (a - b)) (hcd : SmallP 100 (c - d))
    (hT : ∀ i ∈ [2, 4], (ext τ k i [upA k (0, 0)]).map (List.map keyZ) = T i)
    (hN : ∀ i ∈ [2, 4], ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1) :
    meet4 τ k a b c d = meetZ k T a b c d := by
  have hS : ∀ i ∈ [2, 4], ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ w ∈ l, InBox w := by
    intro i hi l hl w hw
    have h := hN i hi l hl w hw
    unfold InBox; unfold SmallP at h
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  unfold meet4 meetZ
  congr 1
  apply List.map_congr_left
  intro i hi
  have hi' : 6 - i ∈ [2, 4] := by simp at hi; rcases hi with rfl | rfl <;> simp
  rw [count_pairs_key _ _ (arcList_inBox hb hbS (hN i hi)) (arcList_inBox hd hdS (hN (6 - i) hi')),
    arcList_keys hb hab (hT i hi) (hS i hi), arcList_keys hd hcd (hT (6 - i) hi') (hS (6 - i) hi')]

/-! ## Far asymmetries from tables -/

/-- The far asymmetry `aF4` read from the tables. -/
def aFZ (k : ℤ) (T : ℕ → List (List ℤ)) (c : ℤ × ℤ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : ℤ :=
  meetZ k T (c - m.1) (c - m.2.1) (c - m.2.2.1) (c - m.2.2.2) - meetZ k T m.1 m.2.1 m.2.2.1 m.2.2.2

/-- What `aF4_eq_aFZ` needs of a shape: lattice start points, all points near the origin. -/
def OkM (c : ℤ × ℤ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : Prop :=
  GoodVec m.2.1 ∧ GoodVec m.2.2.2 ∧ GoodVec (c - m.2.1) ∧ GoodVec (c - m.2.2.2) ∧
  SmallP 100 m.2.1 ∧ SmallP 100 m.2.2.2 ∧ SmallP 100 (c - m.2.1) ∧ SmallP 100 (c - m.2.2.2) ∧
  SmallP 100 (m.1 - m.2.1) ∧ SmallP 100 (m.2.2.1 - m.2.2.2) ∧
  SmallP 100 ((c - m.1) - (c - m.2.1)) ∧ SmallP 100 ((c - m.2.2.1) - (c - m.2.2.2))

instance (c : ℤ × ℤ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : Decidable (OkM c m) := by
  unfold OkM GoodVec; infer_instance

theorem aF4_eq_aFZ {σ : ℤ → ZMod 3} {k : ℤ} {T : ℕ → List (List ℤ)} {c : ℤ × ℤ}
    {m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)}
    (hT : ∀ i ∈ [2, 4], (ext σ k i [upA k (0, 0)]).map (List.map keyZ) = T i)
    (hN : ∀ i ∈ [2, 4], ∀ l ∈ ext σ k i [upA k (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1) (h : OkM c m) :
    aF4 σ k c m = aFZ k T c m := by
  obtain ⟨g1, g2, g3, g4, s1, s2, s3, s4, s5, s6, s7, s8⟩ := h
  unfold aF4 aFZ
  rw [meet4_eq_meetZ g3 g4 s3 s4 s7 s8 hT hN, meet4_eq_meetZ g1 g2 s1 s2 s5 s6 hT hN]

/-! ## Root weights from tables -/

/-- Decoding a key on the box: bilayer, sublayer, planar coordinates. -/
def kjZ (z : ℤ) : ℤ := (z + 262144) / 524288
def kuZ (z : ℤ) : ℤ := (z - kjZ z * 524288) % 2
def kxyZ (z : ℤ) : ℤ := (z - kjZ z * 524288 - kuZ z) / 2
def kxZ (z : ℤ) : ℤ := (kxyZ z + 256) / 512
def kyZ (z : ℤ) : ℤ := kxyZ z - kxZ z * 512

theorem decode_keyZ {a : Atom} (ha : InBox a) :
    kjZ (keyZ a) = a.1 ∧ kuZ (keyZ a) = ((a.2.2 : ℕ) : ℤ) ∧ kxZ (keyZ a) = a.2.1.1 ∧ kyZ (keyZ a) = a.2.1.2 := by
  obtain ⟨j, ⟨x, y⟩, u⟩ := a
  unfold InBox at ha; simp only [abs_le] at ha
  have hu := u.isLt
  have h1 : kjZ (keyZ (j, (x, y), u)) = j := by unfold kjZ keyZ; dsimp only; omega
  have h2 : kuZ (keyZ (j, (x, y), u)) = ((u : ℕ) : ℤ) := by unfold kuZ; rw [h1]; unfold keyZ; dsimp only; omega
  have h3 : kxyZ (keyZ (j, (x, y), u)) = x * 512 + y := by unfold kxyZ; rw [h1, h2]; unfold keyZ; dsimp only; omega
  have h4 : kxZ (keyZ (j, (x, y), u)) = x := by unfold kxZ; rw [h3]; omega
  refine ⟨h1, h2, h4, ?_⟩
  unfold kyZ; rw [h3, h4]; ring

/-- `typB` read from a key. -/
def typZ (w : Atom) (z : ℤ) : Bool :=
  kjZ z == w.1 && kuZ z == ((w.2.2 : ℕ) : ℤ) && ((kxZ z - w.2.1.1) % 3 == 0) && ((kyZ z - w.2.1.2) % 3 == 0)

theorem typZ_keyZ (w : Atom) {a : Atom} (ha : InBox a) : typZ w (keyZ a) = typB w a := by
  obtain ⟨h1, h2, h3, h4⟩ := decode_keyZ ha
  unfold typZ typB
  rw [h1, h2, h3, h4]
  have e : ((((a.2.2 : ℕ) : ℤ) == ((w.2.2 : ℕ) : ℤ)) = (a.2.2 == w.2.2)) := by
    rw [Bool.eq_iff_iff, beq_iff_eq, beq_iff_eq]
    exact ⟨fun h => Fin.ext (by exact_mod_cast h), fun h => by rw [h]⟩
  rw [e]

theorem weight_pairs_key (w : Atom) (L₁ L₂ : List (List Atom)) (h₁ : ∀ l ∈ L₁, ∀ y ∈ l, InBox y)
    (h₂ : ∀ l ∈ L₂, ∀ y ∈ l, InBox y) :
    (((L₁ ×ˢ L₂).filter (fun x => disjB x.1 x.2)).map (fun x => ((x.1 ++ x.2).countP (typB w) : ℤ))).sum =
      ((((L₁.map (List.map keyZ)) ×ˢ (L₂.map (List.map keyZ))).filter (fun x => disjZ x.1 x.2)).map
        (fun x => ((x.1 ++ x.2).countP (typZ w) : ℤ))).sum := by
  rw [product_map_map, List.filter_map, List.map_map]
  have hf : (L₁ ×ˢ L₂).filter ((fun x => disjZ x.1 x.2) ∘ Prod.map (List.map keyZ) (List.map keyZ)) =
      (L₁ ×ˢ L₂).filter (fun x => disjB x.1 x.2) := by
    apply List.filter_congr
    rintro ⟨x, y⟩ hxy
    rw [List.mem_product] at hxy
    simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
    rw [disjB_eq_disjZ (h₁ x hxy.1) (h₂ y hxy.2)]
  rw [hf]
  congr 1
  apply List.map_congr_left
  rintro ⟨x, y⟩ hxy
  have hxy' := List.mem_product.mp (List.mem_filter.mp hxy).1
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, ← List.map_append, List.countP_map]
  congr 1
  apply List.countP_congr
  intro z hz
  rcases List.mem_append.mp hz with hz | hz
  · rw [Function.comp_apply, typZ_keyZ w (h₁ x hxy'.1 z hz)]
  · rw [Function.comp_apply, typZ_keyZ w (h₂ y hxy'.2 z hz)]

/-- The weighted root count of `wRoot4`, read from the tables. -/
def wRootZ (k : ℤ) (T : ℕ → List (List ℤ)) (a b c d : ℤ × ℤ) (w : Atom) : ℤ :=
  ([2, 4].map (fun i => ((((arcsZ k (T i) a b) ×ˢ (arcsZ k (T (6 - i)) c d)).filter
    (fun x => disjZ x.1 x.2)).map (fun x => ((x.1 ++ x.2).countP (typZ w) : ℤ))).sum)).sum

theorem wRoot4_eq_wRootZ {τ : ℤ → ZMod 3} {k : ℤ} {a b c d : ℤ × ℤ} {T : ℕ → List (List ℤ)} (w : Atom)
    (hb : GoodVec b) (hd : GoodVec d) (hbS : SmallP 100 b) (hdS : SmallP 100 d)
    (hab : SmallP 100 (a - b)) (hcd : SmallP 100 (c - d))
    (hT : ∀ i ∈ [2, 4], (ext τ k i [upA k (0, 0)]).map (List.map keyZ) = T i)
    (hN : ∀ i ∈ [2, 4], ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ y ∈ l, SmallP 100 y.2.1) :
    wRoot4 τ k a b c d w = wRootZ k T a b c d w := by
  have hS : ∀ i ∈ [2, 4], ∀ l ∈ ext τ k i [upA k (0, 0)], ∀ y ∈ l, InBox y := by
    intro i hi l hl y hy
    have h := hN i hi l hl y hy
    unfold InBox; unfold SmallP at h
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  unfold wRoot4 wRootZ
  congr 1
  apply List.map_congr_left
  intro i hi
  have hi' : 6 - i ∈ [2, 4] := by simp at hi; rcases hi with rfl | rfl <;> simp
  rw [weight_pairs_key w _ _ (arcList_inBox hb hbS (hN i hi)) (arcList_inBox hd hdS (hN (6 - i) hi')),
    arcList_keys hb hab (hT i hi) (hS i hi), arcList_keys hd hcd (hT (6 - i) hi') (hS (6 - i) hi')]

/-- What `wR4_eq_wRootZ` needs of a shape. -/
def OkR (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : Prop :=
  GoodVec m.2.1 ∧ GoodVec m.2.2.2 ∧ SmallP 100 m.2.1 ∧ SmallP 100 m.2.2.2 ∧
  SmallP 100 (m.1 - m.2.1) ∧ SmallP 100 (m.2.2.1 - m.2.2.2)

instance (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : Decidable (OkR m) := by
  unfold OkR GoodVec; infer_instance

theorem wR4_eq_wRootZ {σ : ℤ → ZMod 3} {k : ℤ} {T : ℕ → List (List ℤ)} {v : Atom}
    {m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)}
    (hT : ∀ i ∈ [2, 4], (ext (mirS σ) (-k) i [upA (-k) (0, 0)]).map (List.map keyZ) = T i)
    (hN : ∀ i ∈ [2, 4], ∀ l ∈ ext (mirS σ) (-k) i [upA (-k) (0, 0)], ∀ y ∈ l, SmallP 100 y.2.1) (h : OkR m) :
    wR4 σ k v m = wRootZ (-k) T m.1 m.2.1 m.2.2.1 m.2.2.2 (mirA v) := by
  obtain ⟨g1, g2, s1, s2, s3, s4⟩ := h
  unfold wR4
  exact wRoot4_eq_wRootZ (mirA v) g1 g2 s1 s2 s3 s4 hT hN

/-! ## Arcs of up to eight edges -/

/-- **Atoms of arcs with at most eight edges lie in bilayers `k`, `k + 1` and `k + 2`.** (For lengths 18 and 20.) -/
theorem arc_layer8 {τ : ℤ → ZMod 3} {k : ℤ} {a b : ℤ × ℤ} {i : ℕ} (hi : i ≤ 8) {l : List Atom}
    (hl : l ∈ FarPaths τ k a b i) {y : Atom} (hy : y ∈ l) : k ≤ y.1 ∧ y.1 ≤ k + 2 := by
  have h := path_ht hl hy
  have hfar := hl.2.2.2.2.2 y hy
  have hu : (y.2.2.val : ℤ) ≤ 1 := by have := y.2.2.isLt; omega
  have hu0 : (0 : ℤ) ≤ y.2.2.val := by positivity
  simp only [ht, upA] at h
  unfold IsFar at hfar
  constructor
  · rcases hfar with h1 | ⟨h1, -⟩ <;> omega
  · simp at h; omega

end LoopEqualityProof
