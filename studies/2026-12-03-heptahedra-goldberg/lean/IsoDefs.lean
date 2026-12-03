module

public import Mathlib
public import DictoHeptahedra.Builds
public import DictoHeptahedra.GPGraphs

@[expose] public section

/-!
# Graph isomorphism certificates for skins 0 and 1

The members of skin `d ≤ 1` of a build are numbered (`memIdx`, `memEnum`); the bond partners of member `a` are the numbers
`nbrIdxs a` (from `nbr`, `Glue.lean`). A certificate is a permutation `π` (with its inverse) of `0, …, M - 1`; `isoOk` checks
that `π` carries the partners of every member exactly onto the neighbours of its image in a given graph. `iso_of_check`
turns a passing check into an isomorphism of the bond graph with that graph.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- The members of skin `d` in one cone, for `d = 0` and `d = 1`. -/
def tileList (d : ℕ) : List Tile :=
  if d = 0 then [Sum.inl 0] else [Sum.inl (eIdx 0), Sum.inl (eIdx 1), Sum.inl (eIdx 2), Sum.inr 0]

/-- The member with number `a`. -/
def memEnum (N d : ℕ) (hN : 0 < N) (a : ℕ) : Fin N × Tile :=
  (⟨a / (tileList d).length % N, Nat.mod_lt _ hN⟩, (tileList d).getD (a % (tileList d).length) (Sum.inl 0))

/-- The position of a member of skin `d ≤ 1` in `tileList d`. -/
def tileCode (d : ℕ) (X : Tile) : ℕ :=
  if d = 0 then 0 else Sum.elim (fun n => if n 0 = 1 then 0 else if n 1 = 1 then 1 else 2) (fun _ => 3) X

/-- The number of a member. -/
def memIdx (d : ℕ) {N : ℕ} (P : Fin N × Tile) : ℕ := P.1 * (tileList d).length + tileCode d P.2

/-- The numbers of the three bond partners of member `a` (build data `B`). -/
def nbrIdxs (B : BData) (N d : ℕ) (hN : 0 < N) (a : ℕ) : List ℕ :=
  (List.finRange 3).map fun k => memIdx d (nbr (bPart B N) (bSg B N) (bSg' B N) (memEnum N d hN a) k)

/-- The certificate check. -/
def isoOk (B : BData) (N d : ℕ) (hN : 0 < N) (M : ℕ) (gp : ℕ → List ℕ) (pi piInv : List ℕ) : Bool :=
  (List.range M).all fun a =>
    decide (memIdx d (memEnum N d hN a) = a) && decide (pi.getD a 0 < M) && decide (piInv.getD (pi.getD a 0) 0 = a) &&
    (nbrIdxs B N d hN a).all (fun y => decide (y < M) && decide (pi.getD y 0 ∈ gp (pi.getD a 0))) &&
    (gp (pi.getD a 0)).all (fun x => decide (x ∈ (nbrIdxs B N d hN a).map fun y => pi.getD y 0))

lemma tileList_length (d : ℕ) (hd : d ≤ 1) : (tileList d).length = (d + 1) ^ 2 := by
  interval_cases d <;> rfl

lemma tileCode_spec {d : ℕ} (hd : d ≤ 1) {X : Tile} (hX : inSkin d X) :
    tileCode d X < (tileList d).length ∧ (tileList d).getD (tileCode d X) (Sum.inl 0) = X := by
  interval_cases d
  · rcases X with n | m
    · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
      simp only [isum] at hs
      have hn : n = 0 := by
        funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega
      subst hn
      simp [tileCode, tileList]
    · exfalso
      obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
      simp only [isum] at hs
      omega
  · rcases X with n | m
    · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
      simp only [isum] at hs
      have c : (n 0 = 1 ∧ n 1 = 0 ∧ n 2 = 0) ∨ (n 0 = 0 ∧ n 1 = 1 ∧ n 2 = 0) ∨ (n 0 = 0 ∧ n 1 = 0 ∧ n 2 = 1) := by
        omega
      rcases c with ⟨a, b, c⟩ | ⟨a, b, c⟩ | ⟨a, b, c⟩
      · have hn : n = eIdx 0 := by
          funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp [eIdx, a, b, c]
        subst hn
        simp [tileCode, tileList, eIdx]
      · have hn : n = eIdx 1 := by
          funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp [eIdx, a, b, c]
        subst hn
        simp [tileCode, tileList, eIdx]
      · have hn : n = eIdx 2 := by
          funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp [eIdx, a, b, c]
        subst hn
        simp [tileCode, tileList, eIdx]
    · obtain ⟨⟨h0, h1, h2⟩, hs⟩ := hX
      simp only [isum] at hs
      have hm : m = 0 := by
        funext l; rcases fin3_cases l with rfl | rfl | rfl <;> simp <;> omega
      subst hm
      simp [tileCode, tileList]

lemma memEnum_memIdx {N d : ℕ} (hN : 0 < N) (hd : d ≤ 1) {P : Fin N × Tile} (hP : inSkin d P.2) :
    memEnum N d hN (memIdx d P) = P ∧ memIdx d P < N * (d + 1) ^ 2 := by
  obtain ⟨t, X⟩ := P
  obtain ⟨hi, hg⟩ := tileCode_spec hd hP
  have hL : 0 < (tileList d).length := by rw [tileList_length d hd]; positivity
  have hdiv : (t * (tileList d).length + tileCode d X) / (tileList d).length = t := by
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ hL, Nat.div_eq_of_lt hi, zero_add]
  have hmod : (t * (tileList d).length + tileCode d X) % (tileList d).length = tileCode d X := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hi]
  refine ⟨?_, ?_⟩
  · simp only [memEnum, memIdx, hdiv, hmod, Nat.mod_eq_of_lt t.2]
    exact Prod.ext rfl hg
  · simp only [memIdx]
    rw [← tileList_length d hd]
    have := t.2
    nlinarith

/-- **A passing certificate gives a graph isomorphism.** -/
theorem iso_of_check {N : ℕ} {s : Fin N → Fin 3 → (Fin 3 → ℝ)} {B : BData} (hF : ClosedFan s (bPart B N) (bSg B N) (bSg' B N))
    (hN : 0 < N) (d : ℕ) (hd : d ≤ 1) (gp : ℕ → List ℕ) (pi piInv : List ℕ)
    (hc : isoOk B N d hN (N * (d + 1) ^ 2) gp pi piInv = true) :
    Nonempty (bondGraph s d ≃g listGraph (N * (d + 1) ^ 2) gp) := by
  set M := N * (d + 1) ^ 2 with hMdef
  simp only [isoOk, List.all_eq_true, List.mem_range, Bool.and_eq_true, decide_eq_true_eq] at hc
  -- the numbering of members
  have hEI : ∀ P : skinMembers (N := N) d, memEnum N d hN (memIdx d P.1) = P.1 ∧ memIdx d P.1 < M := fun P =>
    memEnum_memIdx hN hd (mem_skinMembers.mp P.2)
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
