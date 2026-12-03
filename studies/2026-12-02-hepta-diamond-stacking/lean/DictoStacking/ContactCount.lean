module

public import Mathlib
public import DictoStacking.ContactBall

@[expose] public section

/-!
# Proposition 4 (b), (c): shells and closed walks of the contact network, in every stacking (paper #127)

The contact network of the word's tiling is a `SimpleGraph` on the pieces (`contactGraph`): two pieces are joined when they
touch along a positive area. It is locally finite. For every piece `x`:

* `prop4_counts`: it has 10 neighbours, and the number of pieces at network distance 2 and the numbers of closed walks of
  lengths 3 and 4 at `x` are `vals` of the letters of the four planes nearest `x` (its own two, `j - 1` and `j`, and one beyond
  each side, `j - 2` and `j + 1`) and of its kind;
* `vals_eq`: `vals` is the table `tbl`, by evaluating the integer model for the 16 letter patterns and 2 kinds; so only the six
  sets of every_stacking.py occur, all six occur, and the rules of (c) hold (`prop4_b`, `prop4_c_*`).

The counts on the tiling are moved to the model by `transfer` (ContactBall): walks are counted by `card_fwl_succ`
(`W_{n+1}(u, v) = Σ_{w ~ u} W_n(w, v)`), and closed walks of length 4 use only the neighbour lists of `x` and of its neighbours.

With Claude (Anthropic).
-/

namespace DictoStacking

open DictoBonds (Z3 sv)

theorem ite_one_congr (P Q : Prop) [Decidable P] [Decidable Q] (h : P ↔ Q) :
    (if P then (1 : ℕ) else 0) = if Q then 1 else 0 := by
  split_ifs with hp hq hq
  · rfl
  · exact absurd (h.mp hp) hq
  · exact absurd (h.mpr hq) hp
  · rfl

/-! ## Walk counts in a locally finite graph -/

section Walks

variable {V : Type*} (G : SimpleGraph V) [DecidableEq V] [G.LocallyFinite] [DecidableRel G.Adj]

theorem card_fwl_succ (n : ℕ) (u v : V) :
    (G.finsetWalkLength (n + 1) u v).card = ∑ w ∈ G.neighborFinset u, (G.finsetWalkLength n w v).card := by
  simp only [SimpleGraph.finsetWalkLength]
  rw [Finset.card_biUnion]
  · simp only [Finset.card_map]
    exact (Finset.sum_subtype (p := (· ∈ G.neighborSet u)) (G.neighborFinset u) (fun w => by simp)
      (fun w => (G.finsetWalkLength n w v).card)).symm
  · rintro ⟨x, hx⟩ - ⟨y, hy⟩ - hxy
    rw [Function.onFun, disjoint_iff_inf_le]
    intro p hp
    simp only [Finset.inf_eq_inter, Finset.mem_inter, Finset.mem_map] at hp
    obtain ⟨⟨px, _, rfl⟩, ⟨py, hpy, hp⟩⟩ := hp
    cases hp
    simp at hxy

theorem card_fwl_zero (u v : V) : (G.finsetWalkLength 0 u v).card = if u = v then 1 else 0 := by
  by_cases h : u = v
  · subst h; simp [SimpleGraph.finsetWalkLength]
  · simp [SimpleGraph.finsetWalkLength, h]

theorem card_fwl_one (u v : V) : (G.finsetWalkLength 1 u v).card = if G.Adj u v then 1 else 0 := by
  rw [card_fwl_succ]
  simp only [card_fwl_zero]
  rw [Finset.sum_ite_eq']
  exact ite_one_congr _ _ (SimpleGraph.mem_neighborFinset _ _ _)

theorem card_fwl_two (u v : V) :
    (G.finsetWalkLength 2 u v).card = ∑ w ∈ G.neighborFinset u, (if G.Adj w v then 1 else 0) := by
  rw [show (2 : ℕ) = 1 + 1 from rfl, card_fwl_succ]
  simp only [card_fwl_one]

theorem card_fwl_three (u v : V) :
    (G.finsetWalkLength 3 u v).card =
      ∑ a ∈ G.neighborFinset u, ∑ q ∈ G.neighborFinset a, (if G.Adj q v then 1 else 0) := by
  rw [show (3 : ℕ) = 2 + 1 from rfl, card_fwl_succ]
  simp only [card_fwl_two]

theorem swap_count (q x : V) :
    ∑ r ∈ G.neighborFinset q, (if G.Adj r x then 1 else 0) = ∑ c ∈ G.neighborFinset x, (if G.Adj c q then 1 else 0) := by
  have e : ∀ a c : V, (G.neighborFinset a).filter (fun r => G.Adj r c) = G.neighborFinset a ∩ G.neighborFinset c := by
    intro a c; ext r
    simp only [Finset.mem_filter, Finset.mem_inter, SimpleGraph.mem_neighborFinset]
    exact ⟨fun h => ⟨h.1, h.2.symm⟩, fun h => ⟨h.1, h.2.symm⟩⟩
  rw [← Finset.card_filter, ← Finset.card_filter, e, e, Finset.inter_comm]

/-- Closed walks of length 4 need the neighbour lists of the end and of its neighbours only. -/
theorem card_fwl_four (u v : V) :
    (G.finsetWalkLength 4 u v).card =
      ∑ a ∈ G.neighborFinset u, ∑ q ∈ G.neighborFinset a, ∑ c ∈ G.neighborFinset v, (if G.Adj c q then 1 else 0) := by
  rw [show (4 : ℕ) = 3 + 1 from rfl, card_fwl_succ]
  refine Finset.sum_congr rfl (fun a _ => ?_)
  rw [card_fwl_three]
  exact Finset.sum_congr rfl (fun q _ => swap_count G q v)

end Walks

/-! ## The contact network -/

/-- The pieces of the word's tiling: a lattice vector of `fcc` and a kind (`true` = HI). -/
abbrev Piece := {q : (ℤ × ℤ × ℤ) × Bool // q.1 ∈ fcc}

/-- **The contact network**: two pieces are joined when they touch along a positive area. -/
noncomputable def contactGraph (w : ℕ → Bool) (M : ℕ → P) : SimpleGraph Piece where
  Adj a b := a ≠ b ∧ touches (pieceSet w M a.1.1 a.1.2) (pieceSet w M b.1.1 b.1.2)
  symm := ⟨fun _ _ h => ⟨h.1.symm, (touches_comm _ _).mp h.2⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

/-- The core centre of a piece. -/
noncomputable def coreP (w : ℕ → Bool) (M : ℕ → P) (y : Piece) : P := ptw w M y.1.1 y.1.2 0

/-- The point of the tiling at the model point `q` around the piece `x`. -/
noncomputable def Rm (w : ℕ → Bool) (M : ℕ → P) (x : Piece) (q : Z3) : P :=
  coreP w M x + dl w M (idx x.1.1 - 2) (unscale q)

theorem coreP_inj (w : ℕ → Bool) (M : ℕ → P) {y z : Piece} (h : coreP w M y = coreP w M z) : y = z := by
  have e := core_inj w M y.2 z.2 h
  exact Subtype.ext (Prod.ext (congrArg Prod.fst e) (congrArg Prod.snd e))

theorem Rm_inj (w : ℕ → Bool) (M : ℕ → P) (x : Piece) {q q' : Z3} (h : Rm w M x q = Rm w M x q') : q = q' := by
  unfold Rm at h
  have h1 := add_left_cancel h
  unfold dl at h1
  exact unscale_inj ((gZ w M (idx x.1.1 - 2)).injective (sub_left_inj.mp h1))

theorem centre_Rm (w : ℕ → Bool) (M : ℕ → P) (x : Piece) : coreP w M x = Rm w M x 0 :=
  centre_at_zero w M x.1.1 x.1.2

theorem adj_iff (w : ℕ → Bool) (M : ℕ → P) (y z : Piece) :
    (contactGraph w M).Adj y z ↔
      ((z.1.1, z.1.2) ≠ (y.1.1, y.1.2) ∧ touches (pieceSet w M y.1.1 y.1.2) (pieceSet w M z.1.1 z.1.2)) := by
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨fun e => h1 (Subtype.ext (Prod.ext (congrArg Prod.fst e).symm (congrArg Prod.snd e).symm)), h2⟩
  · rintro ⟨h1, h2⟩
    exact ⟨fun e => h1 (by rw [e]), h2⟩

/-- The letters of the four planes nearest the piece `x`, as a function on `-2, -1, 0, 1`. -/
def pat (b0 b1 b2 b3 : Bool) (k : ℤ) : Bool := if k = -2 then b0 else if k = -1 then b1 else if k = 0 then b2 else b3

def winB (w : ℕ → Bool) (x : Piece) : ℤ → Bool :=
  pat (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1))

theorem winB_spec (w : ℕ → Bool) (x : Piece) (k : ℤ) (h1 : -2 ≤ k) (h2 : k ≤ 1) :
    winB w x k = letter w (idx x.1.1 + k) := by
  unfold winB pat
  by_cases e2 : k = -2
  · rw [if_pos e2]; exact congrArg (letter w) (by omega)
  · rw [if_neg e2]
    by_cases e1 : k = -1
    · rw [if_pos e1]; exact congrArg (letter w) (by omega)
    · rw [if_neg e1]
      by_cases e0 : k = 0
      · rw [if_pos e0]; exact congrArg (letter w) (by omega)
      · rw [if_neg e0]; exact congrArg (letter w) (by omega)

/-- A piece of layer `j - 1`, `j` or `j + 1` at a model point: its neighbours are the pieces at the model neighbours, and each
model neighbour is a piece. -/
theorem good_nbrs (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece) (p : Z3) (hp : (3 : ℤ) ∣ sv p) (y : Piece)
    (hy : coreP w M y = Rm w M x p) (h1 : idx x.1.1 - 1 ≤ idx y.1.1) (h2 : idx y.1.1 ≤ idx x.1.1 + 1) :
    (∀ z : Piece, (contactGraph w M).Adj y z ↔ ∃ q ∈ mN (winB w x) x.1.2 p, coreP w M z = Rm w M x q) ∧
    (∀ q ∈ mN (winB w x) x.1.2 p, (3 : ℤ) ∣ sv q ∧ ∃ z : Piece, coreP w M z = Rm w M x q) := by
  have T := transfer w M hM x.2 x.1.2 (winB w x) (winB_spec w x) p hp y.2 y.1.2 hy h1 h2
  refine ⟨fun z => ?_, fun q hq => ?_⟩
  · rw [adj_iff]; exact T.2.2.1 z.1.1 z.2 z.1.2
  · obtain ⟨h3, t', ht', κ', he⟩ := T.2.2.2 q hq
    exact ⟨h3, ⟨(t', κ'), ht'⟩, he⟩

theorem piece_layer (w : ℕ → Bool) (M : ℕ → P) (x : Piece) (q : Z3) (z : Piece) (h : coreP w M z = Rm w M x q) :
    idx z.1.1 = idx x.1.1 + layOf x.1.2 q :=
  (kind_lay x.1.2 z.1.2 (idx x.1.1) (idx z.1.1) q (lay_eq w M x.2 x.1.2 (idx x.1.1 - 2) q z.2 z.1.2 h)).2

open Classical in
/-- The piece at a model point (any piece if there is none). -/
noncomputable def pc (w : ℕ → Bool) (M : ℕ → P) (x : Piece) (q : Z3) : Piece :=
  if h : ∃ z : Piece, coreP w M z = Rm w M x q then Classical.choose h else x

theorem pc_spec (w : ℕ → Bool) (M : ℕ → P) (x : Piece) {q : Z3} (h : ∃ z : Piece, coreP w M z = Rm w M x q) :
    coreP w M (pc w M x q) = Rm w M x q := by
  unfold pc; rw [dif_pos h]; exact Classical.choose_spec h

theorem pc_eq (w : ℕ → Bool) (M : ℕ → P) (x : Piece) (z : Piece) {q : Z3} (h : coreP w M z = Rm w M x q) :
    pc w M x q = z :=
  coreP_inj w M (by rw [pc_spec w M x ⟨z, h⟩, h])

theorem nbrs_finite (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (v : Piece) :
    ((contactGraph w M).neighborSet v).Finite := by
  have T := good_nbrs w M hM v 0 dvd_sv_zero v (centre_Rm w M v) (by omega) (by omega)
  apply Set.Finite.subset ((mN (winB w v) v.1.2 0).toFinset.finite_toSet.image (pc w M v))
  intro z hz
  obtain ⟨q, hq, hz'⟩ := (T.1 z).mp hz
  exact ⟨q, by simpa using hq, pc_eq w M v z hz'⟩

theorem sum_nbrs (w : ℕ → Bool) (M : ℕ → P) [(contactGraph w M).LocallyFinite] (x y : Piece) (L : List Z3)
    (hnd : L.Nodup) (hadj : ∀ z : Piece, (contactGraph w M).Adj y z ↔ ∃ q ∈ L, coreP w M z = Rm w M x q)
    (hex : ∀ q ∈ L, ∃ z : Piece, coreP w M z = Rm w M x q) (g : Piece → ℕ) :
    ∑ z ∈ (contactGraph w M).neighborFinset y, g z = (L.map (fun q => g (pc w M x q))).sum := by
  have hN : (contactGraph w M).neighborFinset y = L.toFinset.image (pc w M x) := by
    ext z
    rw [SimpleGraph.mem_neighborFinset, hadj z, Finset.mem_image]
    constructor
    · rintro ⟨q, hq, hz⟩; exact ⟨q, List.mem_toFinset.mpr hq, pc_eq w M x z hz⟩
    · rintro ⟨q, hq, rfl⟩
      have hq' := List.mem_toFinset.mp hq
      exact ⟨q, hq', pc_spec w M x (hex q hq')⟩
  rw [hN, Finset.sum_image, List.sum_toFinset _ hnd]
  intro q1 h1 q2 h2 he
  have h1' : q1 ∈ L := by simpa using h1
  have h2' : q2 ∈ L := by simpa using h2
  exact Rm_inj w M x (by rw [← pc_spec w M x (hex q1 h1'), he, pc_spec w M x (hex q2 h2')])

theorem ncard_pc (w : ℕ → Bool) (M : ℕ → P) (x : Piece) (L : List Z3) (hnd : L.Nodup)
    (hex : ∀ q ∈ L, ∃ z : Piece, coreP w M z = Rm w M x q) : (pc w M x '' {q | q ∈ L}).ncard = L.length := by
  rw [Set.InjOn.ncard_image, ← List.coe_toFinset, Set.ncard_coe_finset, List.toFinset_card_of_nodup hnd]
  intro q1 h1 q2 h2 he
  exact Rm_inj w M x (by rw [← pc_spec w M x (hex q1 h1), he, pc_spec w M x (hex q2 h2)])

/-! ## The model counts -/

/-- Pieces at model distance 2. -/
def mS2 (b : ℤ → Bool) (κ0 : Bool) : List Z3 :=
  (((mN b κ0 0).flatMap (mN b κ0)).dedup).filter (fun q => decide (q ≠ 0 ∧ q ∉ mN b κ0 0))

/-- Closed walks of length 3 in the model. -/
def mW3 (b : ℤ → Bool) (κ0 : Bool) : ℕ :=
  ((mN b κ0 0).map fun a => ((mN b κ0 a).map fun q => if q ∈ mN b κ0 0 then 1 else 0).sum).sum

/-- Closed walks of length 4 in the model. -/
def mW4 (b : ℤ → Bool) (κ0 : Bool) : ℕ :=
  ((mN b κ0 0).map fun a => ((mN b κ0 a).map fun q =>
    ((mN b κ0 0).map fun c => if q ∈ mN b κ0 c then 1 else 0).sum).sum).sum

/-- The model is well formed: ten distinct neighbours, each with distinct neighbours, in the layers `-1, 0, 1`. -/
def mOK (b : ℤ → Bool) (κ0 : Bool) : Bool :=
  decide ((mN b κ0 0).length = 10 ∧ (mN b κ0 0).Nodup ∧
    ∀ a ∈ mN b κ0 0, (mN b κ0 a).Nodup ∧ -1 ≤ layOf κ0 a ∧ layOf κ0 a ≤ 1)

/-- (shell 2, closed walks of length 3, of length 4) for the letters of the planes `j - 2, j - 1, j, j + 1` and the kind. -/
def vals (b0 b1 b2 b3 κ : Bool) : ℕ × ℕ × ℕ :=
  ((mS2 (pat b0 b1 b2 b3) κ).length, mW3 (pat b0 b1 b2 b3) κ, mW4 (pat b0 b1 b2 b3) κ)

/-- The six sets of values (shell 2; closed walks 3, 4) of every_stacking.py; the first is the regular tiling's. -/
def six : List (ℕ × ℕ × ℕ) := [(33, 18, 334), (34, 18, 332), (38, 16, 316), (38, 20, 302), (39, 16, 314), (43, 18, 286)]

/-- The model is well formed for all 16 letter patterns and both kinds (kernel evaluation). -/
theorem mOK_all : ∀ b0 b1 b2 b3 κ : Bool, mOK (pat b0 b1 b2 b3) κ = true := by
  decide +kernel

/-- The table of `vals` (letters of the planes `j - 2, j - 1, j, j + 1`, kind `true` = HI), as evaluated (`vals_eq`). -/
def tbl : Bool → Bool → Bool → Bool → Bool → ℕ × ℕ × ℕ
  | false, false, false, false, false => (33, 18, 334)
  | false, false, false, false, true => (33, 18, 334)
  | false, false, false, true, false => (34, 18, 332)
  | false, false, false, true, true => (33, 18, 334)
  | false, false, true, false, false => (38, 20, 302)
  | false, false, true, false, true => (38, 16, 316)
  | false, false, true, true, false => (38, 20, 302)
  | false, false, true, true, true => (38, 16, 316)
  | false, true, false, false, false => (38, 16, 316)
  | false, true, false, false, true => (38, 20, 302)
  | false, true, false, true, false => (39, 16, 314)
  | false, true, false, true, true => (38, 20, 302)
  | false, true, true, false, false => (43, 18, 286)
  | false, true, true, false, true => (43, 18, 286)
  | false, true, true, true, false => (43, 18, 286)
  | false, true, true, true, true => (43, 18, 286)
  | true, false, false, false, false => (33, 18, 334)
  | true, false, false, false, true => (34, 18, 332)
  | true, false, false, true, false => (34, 18, 332)
  | true, false, false, true, true => (34, 18, 332)
  | true, false, true, false, false => (38, 20, 302)
  | true, false, true, false, true => (39, 16, 314)
  | true, false, true, true, false => (38, 20, 302)
  | true, false, true, true, true => (39, 16, 314)
  | true, true, false, false, false => (38, 16, 316)
  | true, true, false, false, true => (38, 20, 302)
  | true, true, false, true, false => (39, 16, 314)
  | true, true, false, true, true => (38, 20, 302)
  | true, true, true, false, false => (43, 18, 286)
  | true, true, true, false, true => (43, 18, 286)
  | true, true, true, true, false => (43, 18, 286)
  | true, true, true, true, true => (43, 18, 286)

/-- **The finite check**: the model's counts for all 16 letter patterns and both kinds (kernel evaluation). -/
theorem vals_eq : ∀ b0 b1 b2 b3 κ : Bool, vals b0 b1 b2 b3 κ = tbl b0 b1 b2 b3 κ := by
  decide +kernel

/-- Only the six sets occur. -/
theorem vals_six : ∀ b0 b1 b2 b3 κ : Bool, vals b0 b1 b2 b3 κ ∈ six := by
  simp only [vals_eq]; decide +kernel

/-- All six occur. -/
theorem six_occur : vals false false false false false = (33, 18, 334) ∧ vals false false false true false = (34, 18, 332) ∧
    vals false true false false false = (38, 16, 316) ∧ vals false false true false false = (38, 20, 302) ∧
    vals false true false true false = (39, 16, 314) ∧ vals false true true false false = (43, 18, 286) := by
  simp only [vals_eq]; decide +kernel

/-- An h among the piece's own two planes excludes the regular set. -/
theorem vals_own_h : ∀ b0 b1 b2 b3 κ : Bool, (b1 = true ∨ b2 = true) → vals b0 b1 b2 b3 κ ≠ (33, 18, 334) := by
  simp only [vals_eq]; decide +kernel

/-- Own two planes c: the regular set or `(34; 18, 332)`. -/
theorem vals_own_c : ∀ b0 b3 κ : Bool, vals b0 false false b3 κ = (33, 18, 334) ∨ vals b0 false false b3 κ = (34, 18, 332) := by
  simp only [vals_eq]; decide +kernel

/-- Own two planes c: `(34; 18, 332)` exactly when the plane beyond on the piece's side is h: the plane above (`j + 1`) for an
H piece, the plane below (`j - 2`) for an HI piece. -/
theorem vals_side : ∀ b0 b3 κ : Bool,
    vals b0 false false b3 κ = (34, 18, 332) ↔ (if κ then b0 else b3) = true := by
  simp only [vals_eq]; decide +kernel

/-- Both kinds have the regular set exactly when the four planes are c. -/
theorem vals_regular : ∀ b0 b1 b2 b3 : Bool, (∀ κ : Bool, vals b0 b1 b2 b3 κ = (33, 18, 334)) ↔
    (b0 = false ∧ b1 = false ∧ b2 = false ∧ b3 = false) := by
  simp only [vals_eq]; decide +kernel

/-! ## Proposition 4 (b), (c) on the tiling -/

/-- **The counts at a piece are the model's.** For every word (crossing-bond axes) and every piece `x` of layer `j`: `x` has
10 neighbours in the contact network, and (pieces at distance 2, closed walks of length 3, closed walks of length 4 at `x`)
is `vals` of the letters of the planes `j - 2, j - 1, j, j + 1` and the kind of `x`. -/
theorem prop4_counts (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece) :
    ((contactGraph w M).neighborSet x).ncard = 10 ∧
    ({y | (contactGraph w M).dist x y = 2}.ncard,
      {p : (contactGraph w M).Walk x x | p.length = 3}.ncard,
      {p : (contactGraph w M).Walk x x | p.length = 4}.ncard) =
      vals (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1))
        x.1.2 := by
  have hok : (mN (winB w x) x.1.2 0).length = 10 ∧ (mN (winB w x) x.1.2 0).Nodup ∧
      ∀ a ∈ mN (winB w x) x.1.2 0, (mN (winB w x) x.1.2 a).Nodup ∧ -1 ≤ layOf x.1.2 a ∧ layOf x.1.2 a ≤ 1 :=
    of_decide_eq_true (mOK_all (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1))
      (letter w (idx x.1.1 + 1)) x.1.2)
  classical
  haveI : (contactGraph w M).LocallyFinite := fun v => (nbrs_finite w M hM v).fintype
  have T0 := good_nbrs w M hM x 0 dvd_sv_zero x (centre_Rm w M x) (by omega) (by omega)
  have ex0 : ∀ a ∈ mN (winB w x) x.1.2 0, ∃ z : Piece, coreP w M z = Rm w M x a := fun a ha => (T0.2 a ha).2
  have TA : ∀ a ∈ mN (winB w x) x.1.2 0,
      (∀ z : Piece, (contactGraph w M).Adj (pc w M x a) z ↔ ∃ q ∈ mN (winB w x) x.1.2 a, coreP w M z = Rm w M x q) ∧
      (∀ q ∈ mN (winB w x) x.1.2 a, (3 : ℤ) ∣ sv q ∧ ∃ z : Piece, coreP w M z = Rm w M x q) := by
    intro a ha
    have hc := pc_spec w M x (ex0 a ha)
    have hl := piece_layer w M x a _ hc
    have hb3 := (hok.2.2 a ha).2
    exact good_nbrs w M hM x a (T0.2 a ha).1 _ hc (by omega) (by omega)
  refine ⟨?_, ?_⟩
  · -- ten neighbours
    have hset : (contactGraph w M).neighborSet x = pc w M x '' {q | q ∈ mN (winB w x) x.1.2 0} := by
      ext z
      simp only [SimpleGraph.mem_neighborSet, Set.mem_image, Set.mem_setOf_eq]
      rw [T0.1 z]
      constructor
      · rintro ⟨q, hq, hz⟩; exact ⟨q, hq, pc_eq w M x z hz⟩
      · rintro ⟨q, hq, rfl⟩; exact ⟨q, hq, pc_spec w M x (ex0 q hq)⟩
    rw [hset, ncard_pc w M x _ hok.2.1 ex0, hok.1]
  have hv : vals (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1))
      x.1.2 = ((mS2 (winB w x) x.1.2).length, mW3 (winB w x) x.1.2, mW4 (winB w x) x.1.2) := rfl
  rw [hv, Prod.mk.injEq, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩
  · -- pieces at distance 2
    have key : ∀ y : Piece, (contactGraph w M).dist x y = 2 ↔ ∃ q ∈ mS2 (winB w x) x.1.2, pc w M x q = y := by
      intro y
      have hd : (contactGraph w M).dist x y = 2 ↔ (contactGraph w M).edist x y = 2 := by
        unfold SimpleGraph.dist; rw [ENat.toNat_eq_iff two_ne_zero]; norm_cast
      rw [hd, SimpleGraph.edist_eq_two_iff]
      constructor
      · rintro ⟨hne, hna, ⟨a, ha⟩⟩
        rw [SimpleGraph.mem_commonNeighbors] at ha
        obtain ⟨a', ha', hca⟩ := (T0.1 a).mp ha.1
        have hpa : pc w M x a' = a := pc_eq w M x a hca
        obtain ⟨q, hq, hcy⟩ := ((TA a' ha').1 y).mp (by rw [hpa]; exact ha.2.symm)
        refine ⟨q, ?_, pc_eq w M x y hcy⟩
        unfold mS2
        simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq]
        refine ⟨⟨a', ha', hq⟩, ?_, ?_⟩
        · rintro rfl
          exact hne (coreP_inj w M (hcy.trans (centre_Rm w M x).symm)).symm
        · intro hqN
          exact hna ((T0.1 y).mpr ⟨q, hqN, hcy⟩)
      · rintro ⟨q, hq, rfl⟩
        unfold mS2 at hq
        simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq] at hq
        obtain ⟨⟨a', ha', hqa⟩, hq0, hqN⟩ := hq
        have hcq := pc_spec w M x ((TA a' ha').2 q hqa).2
        refine ⟨?_, ?_, ⟨pc w M x a', ?_⟩⟩
        · intro e
          apply hq0
          exact Rm_inj w M x (hcq.symm.trans ((congrArg (coreP w M) e).symm.trans (centre_Rm w M x)))
        · intro hadj
          obtain ⟨r, hr, hcr⟩ := (T0.1 _).mp hadj
          exact hqN (by rw [Rm_inj w M x (hcq.symm.trans hcr)]; exact hr)
        · rw [SimpleGraph.mem_commonNeighbors]
          exact ⟨(T0.1 _).mpr ⟨a', ha', pc_spec w M x (ex0 a' ha')⟩, (((TA a' ha').1 _).mpr ⟨q, hqa, hcq⟩).symm⟩
    have hset : {y | (contactGraph w M).dist x y = 2} = pc w M x '' {q | q ∈ mS2 (winB w x) x.1.2} := by
      ext y
      rw [Set.mem_setOf_eq, key y]
      simp only [Set.mem_image, Set.mem_setOf_eq]
    have hex2 : ∀ q ∈ mS2 (winB w x) x.1.2, ∃ z : Piece, coreP w M z = Rm w M x q := by
      intro q hq
      unfold mS2 at hq
      simp only [List.mem_filter, List.mem_dedup, List.mem_flatMap, decide_eq_true_eq] at hq
      obtain ⟨⟨a', ha', hqa⟩, -, -⟩ := hq
      exact ((TA a' ha').2 q hqa).2
    rw [hset, ncard_pc w M x (mS2 (winB w x) x.1.2) (List.Nodup.filter _ (List.nodup_dedup _)) hex2]
  · -- closed walks of length 3
    rw [← SimpleGraph.coe_finsetWalkLength_eq, Set.ncard_coe_finset, card_fwl_three]
    rw [sum_nbrs w M x x _ hok.2.1 T0.1 ex0]
    unfold mW3
    congr 1
    apply List.map_congr_left
    intro a ha
    rw [sum_nbrs w M x (pc w M x a) _ (hok.2.2 a ha).1 (TA a ha).1 (fun q hq => ((TA a ha).2 q hq).2)]
    congr 1
    apply List.map_congr_left
    intro q hq
    apply ite_one_congr
    have hcq := pc_spec w M x ((TA a ha).2 q hq).2
    constructor
    · intro h
      obtain ⟨r, hr, hcr⟩ := (T0.1 _).mp h.symm
      rw [Rm_inj w M x (hcq.symm.trans hcr)]; exact hr
    · intro h
      exact ((T0.1 _).mpr ⟨q, h, hcq⟩).symm
  · -- closed walks of length 4
    rw [← SimpleGraph.coe_finsetWalkLength_eq, Set.ncard_coe_finset, card_fwl_four]
    rw [sum_nbrs w M x x _ hok.2.1 T0.1 ex0]
    unfold mW4
    congr 1
    apply List.map_congr_left
    intro a ha
    rw [sum_nbrs w M x (pc w M x a) _ (hok.2.2 a ha).1 (TA a ha).1 (fun q hq => ((TA a ha).2 q hq).2)]
    congr 1
    apply List.map_congr_left
    intro q hq
    rw [sum_nbrs w M x x _ hok.2.1 T0.1 ex0]
    congr 1
    apply List.map_congr_left
    intro c hc
    apply ite_one_congr
    have hcq := pc_spec w M x ((TA a ha).2 q hq).2
    constructor
    · intro h
      obtain ⟨r, hr, hcr⟩ := ((TA c hc).1 _).mp h
      rw [Rm_inj w M x (hcq.symm.trans hcr)]; exact hr
    · intro h
      exact ((TA c hc).1 _).mpr ⟨q, h, hcq⟩

/-- (pieces at network distance 2, closed walks of length 3, closed walks of length 4) at the piece `x`. -/
noncomputable def counts (w : ℕ → Bool) (M : ℕ → P) (x : Piece) : ℕ × ℕ × ℕ :=
  ({y | (contactGraph w M).dist x y = 2}.ncard,
    {p : (contactGraph w M).Walk x x | p.length = 3}.ncard,
    {p : (contactGraph w M).Walk x x | p.length = 4}.ncard)

theorem counts_eq (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece) :
    counts w M x =
      vals (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1)) x.1.2 :=
  (prop4_counts w M hM x).2

/-- **Proposition 4 (a), as a graph.** Every piece has exactly ten neighbours in the contact network. -/
theorem ten_neighbours (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece) :
    ((contactGraph w M).neighborSet x).ncard = 10 :=
  (prop4_counts w M hM x).1

/-- **Proposition 4 (b).** At every piece of every stacking the counts are one of the six sets. -/
theorem prop4_b (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece) : counts w M x ∈ six := by
  rw [counts_eq w M hM x]; exact vals_six _ _ _ _ _

/-- **Proposition 4 (c): the four nearest planes decide.** Two pieces of the same kind, in any two stackings, whose four
nearest planes have the same letters, have the same counts. -/
theorem prop4_c_local (w w' : ℕ → Bool) (M M' : ℕ → P) (hM : axesOK w M) (hM' : axesOK w' M') (x x' : Piece)
    (hk : x.1.2 = x'.1.2) (h0 : letter w (idx x.1.1 - 2) = letter w' (idx x'.1.1 - 2))
    (h1 : letter w (idx x.1.1 - 1) = letter w' (idx x'.1.1 - 1)) (h2 : letter w (idx x.1.1) = letter w' (idx x'.1.1))
    (h3 : letter w (idx x.1.1 + 1) = letter w' (idx x'.1.1 + 1)) : counts w M x = counts w' M' x' := by
  rw [counts_eq w M hM x, counts_eq w' M' hM' x', hk, h0, h1, h2, h3]

/-- **Proposition 4 (c).** An h among the piece's own two planes: never the regular set. -/
theorem prop4_c_own_h (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece)
    (h : letter w (idx x.1.1 - 1) = true ∨ letter w (idx x.1.1) = true) : counts w M x ≠ (33, 18, 334) := by
  rw [counts_eq w M hM x]; exact vals_own_h _ _ _ _ _ h

/-- **Proposition 4 (c).** Own two planes c: the regular set, or `(34; 18, 332)` exactly when the plane beyond on the piece's
side is h (above for an H piece, below for an HI piece). -/
theorem prop4_c_own_c (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) (x : Piece)
    (h1 : letter w (idx x.1.1 - 1) = false) (h2 : letter w (idx x.1.1) = false) :
    (counts w M x = (33, 18, 334) ∨ counts w M x = (34, 18, 332)) ∧
    (counts w M x = (34, 18, 332) ↔
      (if x.1.2 then letter w (idx x.1.1 - 2) else letter w (idx x.1.1 + 1)) = true) := by
  rw [counts_eq w M hM x, h1, h2]
  exact ⟨vals_own_c _ _ _, vals_side _ _ _⟩

/-- **Proposition 4 (c).** Both pieces at a lattice vector have the regular set exactly when the four nearest planes are c. -/
theorem prop4_c_regular (w : ℕ → Bool) (M : ℕ → P) (hM : axesOK w M) {t : ℤ × ℤ × ℤ} (ht : t ∈ fcc) :
    (∀ κ : Bool, counts w M ⟨(t, κ), ht⟩ = (33, 18, 334)) ↔
      (letter w (idx t - 2) = false ∧ letter w (idx t - 1) = false ∧ letter w (idx t) = false ∧
        letter w (idx t + 1) = false) := by
  have e : ∀ κ : Bool, counts w M ⟨(t, κ), ht⟩ =
      vals (letter w (idx t - 2)) (letter w (idx t - 1)) (letter w (idx t)) (letter w (idx t + 1)) κ :=
    fun κ => counts_eq w M hM ⟨(t, κ), ht⟩
  simp only [e]
  exact vals_regular _ _ _ _

end DictoStacking
