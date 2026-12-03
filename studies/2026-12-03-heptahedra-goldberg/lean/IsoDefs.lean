module

public import Mathlib
public import DictoHeptahedra.Builds
public import DictoHeptahedra.GPGraphs

@[expose] public section

/-!
# Graph isomorphism certificates for skins

The members of skin `d ≤ 1` of a build are numbered (`memIdx`, `memEnum`); the bond partners of member `a` are the numbers
`nbrIdxs a` (from `nbr`, `Glue.lean`). A certificate is a permutation `π` (with its inverse) of `0, …, M - 1`; `isoOk` checks
that `π` carries the partners of every member exactly onto the neighbours of its image in a given graph. `iso_of_check`
turns a passing check into an isomorphism of the bond graph with that graph.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- The members of skin `d` in one cone, in the order of `skinTile d` on `[0, d]²`. -/
def tileList (d : ℕ) : List Tile := (List.range ((d + 1) ^ 2)).map fun c => skinTile d (c / (d + 1), c % (d + 1))

/-- The member with number `a`. -/
def memEnum (N d : ℕ) (hN : 0 < N) (a : ℕ) : Fin N × Tile :=
  (⟨a / (tileList d).length % N, Nat.mod_lt _ hN⟩, (tileList d).getD (a % (tileList d).length) (Sum.inl 0))

/-- The position of a member of skin `d` in `tileList d`. -/
def tileCode (d : ℕ) (X : Tile) : ℕ :=
  Sum.elim (fun n => (n 0).toNat * (d + 1) + (n 1).toNat)
    (fun m => ((d : ℤ) - m 1).toNat * (d + 1) + ((d : ℤ) - m 0).toNat) X

/-- The number of a member. -/
def memIdx (d : ℕ) {N : ℕ} (P : Fin N × Tile) : ℕ := P.1 * (tileList d).length + tileCode d P.2

/-- The numbers of the three bond partners of member `a` (build data `B`). -/
def nbrIdxs (B : BData) (N d : ℕ) (hN : 0 < N) (a : ℕ) : List ℕ :=
  (List.finRange 3).map fun k => memIdx d (nbr (bPart B N) (bSg B N) (bSg' B N) (memEnum N d hN a) k)

/-- The certificate check for member `a`. -/
def isoT (B : BData) (N d : ℕ) (hN : 0 < N) (M : ℕ) (gp : ℕ → List ℕ) (pi piInv : List ℕ) (a : ℕ) : Bool :=
    decide (memIdx d (memEnum N d hN a) = a) && decide (pi.getD a 0 < M) && decide (piInv.getD (pi.getD a 0) 0 = a) &&
    (nbrIdxs B N d hN a).all (fun y => decide (y < M) && decide (pi.getD y 0 ∈ gp (pi.getD a 0))) &&
    (gp (pi.getD a 0)).all (fun x => decide (x ∈ (nbrIdxs B N d hN a).map fun y => pi.getD y 0))

/-- The certificate check. -/
def isoOk (B : BData) (N d : ℕ) (hN : 0 < N) (M : ℕ) (gp : ℕ → List ℕ) (pi piInv : List ℕ) : Bool :=
  (List.range M).all (isoT B N d hN M gp pi piInv)

/-- A check over `0, …, N - 1` from checks over blocks of length `B` (so that each block can be its own declaration). -/
lemma all_range_of_blocks (f : ℕ → Bool) (N B : ℕ) (hB : 0 < B)
    (h : ∀ j, j * B < N → (List.range' (j * B) B).all f = true) : (List.range N).all f = true := by
  rw [List.all_eq_true]
  intro t ht
  rw [List.mem_range] at ht
  have hj := h (t / B) (lt_of_le_of_lt (Nat.div_mul_le_self t B) ht)
  rw [List.all_eq_true] at hj
  exact hj t (List.mem_range'_1.mpr ⟨Nat.div_mul_le_self t B, by have := Nat.lt_div_mul_add (a := t) hB; omega⟩)

lemma tileList_length (d : ℕ) : (tileList d).length = (d + 1) ^ 2 := by
  simp [tileList]

lemma divmod_pair {d i j : ℕ} (hj : j ≤ d) : (i * (d + 1) + j) / (d + 1) = i ∧ (i * (d + 1) + j) % (d + 1) = j := by
  have h : 0 < d + 1 := by omega
  refine ⟨?_, ?_⟩
  · rw [Nat.add_comm, Nat.add_mul_div_right _ _ h, Nat.div_eq_of_lt (by omega), zero_add]
  · rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt (by omega)]

lemma tileCode_spec {d : ℕ} {X : Tile} (hX : inSkin d X) :
    tileCode d X < (tileList d).length ∧ (tileList d).getD (tileCode d X) (Sum.inl 0) = X := by
  rw [tileList_length]
  have key : ∀ i j : ℕ, i ≤ d → j ≤ d → skinTile d (i, j) = X → i * (d + 1) + j < (d + 1) ^ 2 ∧
      (tileList d).getD (i * (d + 1) + j) (Sum.inl 0) = X := fun i j hi hj h => by
    have hc : i * (d + 1) + j < (d + 1) ^ 2 := by nlinarith
    refine ⟨hc, ?_⟩
    rw [List.getD_eq_getElem _ _ (by rw [tileList_length]; exact hc)]
    simp only [tileList, List.getElem_map, List.getElem_range]
    rw [(divmod_pair hj).1, (divmod_pair hj).2, h]
  rcases X with n | m
  · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
    simp only [isum] at hs
    refine key (n 0).toNat (n 1).toNat (by omega) (by omega) ?_
    unfold skinTile
    rw [if_pos (by simp only; omega)]
    congr 1
    funext l
    rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega
  · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
    simp only [isum] at hs
    refine key ((d : ℤ) - m 1).toNat ((d : ℤ) - m 0).toNat (by omega) (by omega) ?_
    unfold skinTile
    rw [if_neg (by simp only; omega)]
    congr 1
    funext l
    rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega

lemma memEnum_memIdx {N d : ℕ} (hN : 0 < N) {P : Fin N × Tile} (hP : inSkin d P.2) :
    memEnum N d hN (memIdx d P) = P ∧ memIdx d P < N * (d + 1) ^ 2 := by
  obtain ⟨t, X⟩ := P
  obtain ⟨hi, hg⟩ := tileCode_spec hP
  have hL : 0 < (tileList d).length := by rw [tileList_length d]; positivity
  have hdiv : (t * (tileList d).length + tileCode d X) / (tileList d).length = t := by
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ hL, Nat.div_eq_of_lt hi, zero_add]
  have hmod : (t * (tileList d).length + tileCode d X) % (tileList d).length = tileCode d X := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hi]
  refine ⟨?_, ?_⟩
  · simp only [memEnum, memIdx, hdiv, hmod, Nat.mod_eq_of_lt t.2]
    exact Prod.ext rfl hg
  · simp only [memIdx]
    rw [← tileList_length d]
    have := t.2
    nlinarith

/-- **A passing certificate gives a graph isomorphism.** -/
theorem iso_of_check {N : ℕ} {s : Fin N → Fin 3 → (Fin 3 → ℝ)} {B : BData} (hF : ClosedFan s (bPart B N) (bSg B N) (bSg' B N))
    (hN : 0 < N) (d : ℕ) (gp : ℕ → List ℕ) (pi piInv : List ℕ)
    (hc : isoOk B N d hN (N * (d + 1) ^ 2) gp pi piInv = true) :
    Nonempty (bondGraph s d ≃g listGraph (N * (d + 1) ^ 2) gp) := by
  set M := N * (d + 1) ^ 2 with hMdef
  simp only [isoOk, isoT, List.all_eq_true, List.mem_range, Bool.and_eq_true, decide_eq_true_eq] at hc
  -- the numbering of members
  have hEI : ∀ P : skinMembers (N := N) d, memEnum N d hN (memIdx d P.1) = P.1 ∧ memIdx d P.1 < M := fun P =>
    memEnum_memIdx hN (mem_skinMembers.mp P.2)
  have hidx_inj : ∀ P Q : skinMembers (N := N) d, memIdx d P.1 = memIdx d Q.1 → P = Q := fun P Q h => by
    apply Subtype.ext
    rw [← (hEI P).1, ← (hEI Q).1, h]
  let f : skinMembers (N := N) d → Fin M := fun P => ⟨pi.getD (memIdx d P.1) 0, (hc _ (hEI P).2).1.1.1.2⟩
  have hpi_inj : ∀ a b, a < M → b < M → pi.getD a 0 = pi.getD b 0 → a = b := fun a b ha hb h => by
    rw [← (hc a ha).1.1.2, ← (hc b hb).1.1.2, h]
  have hf : Function.Injective f := fun P Q h =>
    hidx_inj P Q (hpi_inj _ _ (hEI P).2 (hEI Q).2 (congrArg Fin.val h))
  have hcard : Fintype.card (skinMembers (N := N) d) = Fintype.card (Fin M) := by
    rw [Fintype.card_coe, card_skinMembers, Fintype.card_fin]
  have hbij : Function.Bijective f := (Fintype.bijective_iff_injective_and_card f).mpr ⟨hf, hcard⟩
  -- adjacency in the bond graph = partner numbers
  have hadj : ∀ P Q : skinMembers (N := N) d,
      (bondGraph s d).Adj P Q ↔ memIdx d Q.1 ∈ nbrIdxs B N d hN (memIdx d P.1) := fun P Q => by
    have hP := mem_skinMembers.mp P.2
    obtain ⟨hsk, hne, -, hR⟩ := nbr_spec hF d hP
    rw [bondGraph_adj]
    simp only [nbrIdxs, (hEI P).1, List.mem_map, List.mem_finRange, true_and]
    constructor
    · rintro ⟨hPQ, hc'⟩
      obtain ⟨k, hk⟩ := (hR Q.1 (mem_skinMembers.mp Q.2) (fun h => hPQ (Subtype.ext h.symm))).mp hc'
      exact ⟨k, by rw [hk]⟩
    · rintro ⟨k, hk⟩
      have hQ : Q = ⟨nbr (bPart B N) (bSg B N) (bSg' B N) P.1 k, mem_skinMembers.mpr (hsk k)⟩ :=
        hidx_inj _ _ hk.symm
      have hQP : Q.1 = nbr (bPart B N) (bSg B N) (bSg' B N) P.1 k := congrArg Subtype.val hQ
      refine ⟨fun h => hne k (by rw [← hQP, h]), (hR Q.1 (mem_skinMembers.mp Q.2) ?_).mpr ⟨k, hQP⟩⟩
      intro h
      apply hne k
      rw [← hQP, h]
  -- adjacency in the bond graph = neighbours of the image
  have hgp : ∀ P Q : skinMembers (N := N) d,
      (bondGraph s d).Adj P Q ↔ pi.getD (memIdx d Q.1) 0 ∈ gp (pi.getD (memIdx d P.1) 0) := fun P Q => by
    rw [hadj]
    have h1 := (hc _ (hEI P).2).1.2
    have h2 := (hc _ (hEI P).2).2
    constructor
    · intro h; exact (h1 _ h).2
    · intro h
      obtain ⟨y, hy, hyQ⟩ := List.mem_map.mp (h2 _ h)
      have := hpi_inj _ _ (h1 y hy).1 (hEI Q).2 hyQ
      rwa [this] at hy
  refine ⟨⟨Equiv.ofBijective f hbij, fun {P Q} => ?_⟩⟩
  simp only [Equiv.ofBijective_apply, listGraph, SimpleGraph.fromRel_adj]
  constructor
  · rintro ⟨hne, h | h⟩
    · exact (hgp P Q).mpr h
    · exact (bondGraph s d).adj_symm ((hgp Q P).mpr h)
  · intro h
    refine ⟨fun e => ?_, Or.inl ((hgp P Q).mp h)⟩
    have e' := hf e
    subst e'
    exact (bondGraph s d).irrefl h

end DictoHeptahedraProof
