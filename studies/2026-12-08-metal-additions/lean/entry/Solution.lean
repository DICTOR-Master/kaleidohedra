module

public import Mathlib

@[expose] public section

/-!
# Close-packed stackings: keyed assemblies are exactly the stackings, words and stackings correspond (proved)

Source: DICTO, *A Key for the Close-Packed Stackings*, draft of 8 December 2026, Theorem 6 (rigidity and words), its
combinatorial core, and the dot rule in an abstract form.

**Model.** Layers are indexed by `ℤ`; the sites of a layer are the points of the triangular lattice, coordinates `ℤ × ℤ`,
with the six in-plane neighbours `±(1,0)`, `±(0,1)`, `±(1,-1)` (`tri`). An assembly of keyed cells gives each site of
each layer a position `pos i p : ZMod 3` (A, B, C) and a cell `τ i p : Bool` (`true` = trapezo-rhombic dodecahedron, h;
`false` = rhombic dodecahedron, c). The geometric facts proved exactly in the paper enter as hypotheses of
`assembly_is_stacking`: in-plane faces join translates, so in-plane neighbours have the same position (`hpos`);
between-layer faces join a cell to the layer above over a different position (`hstep`); each cell fits the layers next
to it, the RD (turned) with them over two different positions, the TRD (mirrored) over the same one (`htype`). The
indexing of layers and sites itself (one layer per height, the sites of a layer forming one triangular lattice) is the
paper's steps (1)-(2) and is presupposed here.

**Informal statements.** `assembly_is_stacking`: such an assembly is a close-packed stacking, every layer over one
position, consecutive layers different, every cell the cell of its layer's letter; `stacking_is_assembly`: conversely.
`tri_connected`: the triangular lattice is connected through in-plane neighbours; `layers_uniform`: the abstract lemma;
`keep_iff_word`: a labelling of the sites that agrees across in-plane neighbours is exactly one given by a word, one value
per layer, and the word is unique. `next_position`: the letter of a layer decides the next position (h repeats the layer
below, c takes the third). `stacking_of_word`: every word in h and c is the letter word of exactly one stacking for each
choice of two different first positions. Controls: `needs_inplane_keep`, `needs_step` (drop `hpos`, or drop `hstep`, and
an assembly that is not a stacking exists), `no_keep_mixed` (abstract). `dot_fits_iff`, `dot_kills_half_turn`: on an
abstract between-layer rhombus, of the four matchings that keep obtuse corners on obtuse corners the dot admits exactly
two, never a matching together with its half-turn; the rhombus geometry is a modelling assumption.
-/

namespace DictoMetal

/-- The six in-plane neighbours of the triangular lattice. -/
def tri (p q : ℤ × ℤ) : Prop :=
  q = p + (1, 0) ∨ q = p + (-1, 0) ∨ q = p + (0, 1) ∨ q = p + (0, -1) ∨ q = p + (1, -1) ∨ q = p + (-1, 1)

/-- A stacking: positions of the layers, consecutive layers different. -/
def IsStacking (a : ℤ → ZMod 3) : Prop := ∀ i, a (i + 1) ≠ a i

/-- The letter of a layer: `true` (h) when the layers below and above lie over the same position. -/
def letter (a : ℤ → ZMod 3) (i : ℤ) : Bool := decide (a (i - 1) = a (i + 1))

/-- The third position: for `p ≠ q` in `ZMod 3`, `-p - q` is the position other than `p` and `q`. -/
def nxt (p q : ZMod 3) (b : Bool) : ZMod 3 := if b then p else -p - q

/-- The four matchings of two between-layer rhombi that keep obtuse corners on obtuse corners, as maps of corner indices
(corners in cyclic order 0 = the pole corner, obtuse, carrying the dot; 1 acute; 2 = the obtuse corner opposite the dot; 3 acute): the rotations `k ↦ k + r` and
the reflections `k ↦ r - k`, `r ∈ {0, 2}`. -/
abbrev matching (r : Fin 4) (s : Bool) (k : Fin 4) : Fin 4 := if s then r - k else k + r

/-- The dot rule: B's dot (corner 0) lands on the corner of A opposite A's dot (corner 2). -/
abbrev dotFits (r : Fin 4) (s : Bool) : Prop := matching r s 0 = 2

-- END DEFINITIONS

variable {P : Type*}

/-- Abstract core: in-plane keep plus in-plane connectedness make every layer carry one value. -/
theorem layers_uniform {α : Type*} (adj : P → P → Prop) (τ : ℤ → P → α)
    (hk : ∀ i p q, adj p q → τ i p = τ i q)
    (hconn : ∀ p q, Relation.ReflTransGen adj p q) (p0 : P) :
    ∀ i p, τ i p = τ i p0 := by
  intro i p
  induction hconn p0 p with
  | refl => rfl
  | @tail b c _ h ih => exact (hk i b c h).symm.trans ih

private theorem tri_line1 (p : ℤ × ℤ) (n : ℤ) : Relation.ReflTransGen tri p (p + (n, 0)) := by
  induction n using Int.induction_on with
  | zero => rw [show p + ((0 : ℤ), (0 : ℤ)) = p by ext <;> simp]
  | succ k ih =>
    refine ih.tail ?_
    refine Or.inl ?_
    ext <;> simp only [Prod.fst_add, Prod.snd_add] <;> ring
  | pred k ih =>
    refine ih.tail ?_
    refine Or.inr (Or.inl ?_)
    ext <;> simp only [Prod.fst_add, Prod.snd_add] <;> ring

private theorem tri_line2 (p : ℤ × ℤ) (n : ℤ) : Relation.ReflTransGen tri p (p + (0, n)) := by
  induction n using Int.induction_on with
  | zero => rw [show p + ((0 : ℤ), (0 : ℤ)) = p by ext <;> simp]
  | succ k ih =>
    refine ih.tail ?_
    refine Or.inr (Or.inr (Or.inl ?_))
    ext <;> simp only [Prod.fst_add, Prod.snd_add] <;> ring
  | pred k ih =>
    refine ih.tail ?_
    refine Or.inr (Or.inr (Or.inr (Or.inl ?_)))
    ext <;> simp only [Prod.fst_add, Prod.snd_add] <;> ring

/-- Every layer of the triangular lattice is connected through in-plane neighbours. -/
theorem tri_connected (p q : ℤ × ℤ) : Relation.ReflTransGen tri p q := by
  have h1 := tri_line1 p (q.1 - p.1)
  have h2 := tri_line2 (p + (q.1 - p.1, 0)) (q.2 - p.2)
  have e : p + (q.1 - p.1, 0) + (0, q.2 - p.2) = q := by ext <;> simp
  rw [e] at h2
  exact h1.trans h2

/-- In-plane keep on the triangular lattice holds exactly for the labellings given by a word, and the word is unique. -/
theorem keep_iff_word {α : Type*} (τ : ℤ → ℤ × ℤ → α) :
    (∀ i p q, tri p q → τ i p = τ i q) ↔ ∃! x : ℤ → α, ∀ i p, τ i p = x i := by
  constructor
  · intro hk
    refine ⟨fun i => τ i 0, fun i p => layers_uniform tri τ hk tri_connected 0 i p, ?_⟩
    intro y hy; funext i; exact (hy i 0).symm
  · rintro ⟨x, hx, -⟩ i p q _
    rw [hx i p, hx i q]

/-- **Theorem 6, combinatorial core**: an assembly whose in-plane faces join translates, whose between-layer faces join cells
over different positions, and whose cells fit the layers next to them, is a close-packed stacking with every cell the cell of its
layer's letter. -/
theorem assembly_is_stacking (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool)
    (hpos : ∀ i p q, tri p q → pos i p = pos i q)
    (hstep : ∀ i p, pos (i + 1) p ≠ pos i p)
    (htype : ∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) :
    ∃ a : ℤ → ZMod 3, IsStacking a ∧ (∀ i p, pos i p = a i) ∧ ∀ i p, τ i p = letter a i := by
  have hu := layers_uniform tri pos hpos tri_connected 0
  refine ⟨fun i => pos i 0, fun i => hstep i 0, fun i p => hu i p, fun i p => ?_⟩
  rw [htype i p, hu (i - 1) p, hu (i + 1) p]
  rfl

/-- Conversely every stacking is such an assembly. -/
theorem stacking_is_assembly (a : ℤ → ZMod 3) (ha : IsStacking a) :
    (∀ i p q, tri p q → (fun i (_ : ℤ × ℤ) => a i) i p = (fun i (_ : ℤ × ℤ) => a i) i q) ∧
    (∀ i (_ : ℤ × ℤ), a (i + 1) ≠ a i) ∧
    (∀ i (_ : ℤ × ℤ), letter a i = decide (a (i - 1) = a (i + 1))) := by
  exact ⟨fun _ _ _ _ => rfl, fun i _ => ha i, fun _ _ => rfl⟩

/-- The letter of a layer decides the next position: mirrored (h) repeats the layer below, turned (c) takes the third. -/
theorem next_position (a : ℤ → ZMod 3) (ha : IsStacking a) (i : ℤ) :
    a (i + 1) = nxt (a (i - 1)) (a i) (letter a i) := by
  have h1 : a (i + 1) ≠ a i := ha i
  have h2 : a (i - 1) ≠ a i := by
    intro h; have := ha (i - 1); rw [sub_add_cancel] at this; exact this h.symm
  unfold letter
  generalize a (i - 1) = p at h2 ⊢
  generalize a i = q at h1 h2 ⊢
  generalize a (i + 1) = r at h1 ⊢
  revert p q r; decide

private theorem nxt_ne : ∀ (p q : ZMod 3) (b : Bool), p ≠ q → nxt p q b ≠ q := by decide
private theorem nxt_letter : ∀ (p q : ZMod 3) (b : Bool), p ≠ q → decide (p = nxt p q b) = b := by decide
private theorem nxt_letter' : ∀ (p q : ZMod 3) (b : Bool), p ≠ q → decide (nxt q p b = q) = b := by decide
private theorem pos_unique : ∀ (p q r r' : ZMod 3) (b : Bool), r ≠ q → r' ≠ q →
    decide (p = r) = b → decide (p = r') = b → p ≠ q → r = r' := by decide

private theorem stacking_unique (b c : ℤ → ZMod 3) (hb : IsStacking b) (hc : IsStacking c) (h0 : b 0 = c 0)
    (h1 : b 1 = c 1) (hl : ∀ i, letter b i = letter c i) : b = c := by
  have back : ∀ (d : ℤ → ZMod 3), IsStacking d → ∀ i, d i ≠ d (i - 1) := fun d hd i h => by
    have := hd (i - 1); rw [sub_add_cancel] at this; exact this h
  have up : ∀ i, b (i - 1) = c (i - 1) → b i = c i → b (i + 1) = c (i + 1) := by
    intro i hm hi
    refine pos_unique (b (i - 1)) (b i) (b (i + 1)) (c (i + 1)) (letter b i) (hb i)
      (by rw [hi]; exact hc i) rfl ?_ (fun h => back b hb i h.symm)
    rw [hm, hl]; rfl
  have down : ∀ i, b i = c i → b (i + 1) = c (i + 1) → b (i - 1) = c (i - 1) := by
    intro i hi hp
    refine pos_unique (b (i + 1)) (b i) (b (i - 1)) (c (i - 1)) (letter b i) (fun h => back b hb i h.symm)
      (by rw [hi]; exact fun h => back c hc i h.symm) ?_ ?_ (hb i)
    · exact decide_eq_decide.mpr eq_comm
    · rw [hp, hl]; exact decide_eq_decide.mpr eq_comm
  have fw : ∀ n : ℕ, b n = c n ∧ b ((n : ℤ) + 1) = c ((n : ℤ) + 1) := by
    intro n; induction n with
    | zero => exact ⟨by simpa using h0, by simpa using h1⟩
    | succ n ih =>
      push_cast
      refine ⟨ih.2, up _ (by simpa using ih.1) ih.2⟩
  have bw : ∀ n : ℕ, b (-(n : ℤ)) = c (-(n : ℤ)) ∧ b (-(n : ℤ) + 1) = c (-(n : ℤ) + 1) := by
    intro n; induction n with
    | zero => exact ⟨by simpa using h0, by simpa using h1⟩
    | succ n ih =>
      have e : -((n + 1 : ℕ) : ℤ) = -(n : ℤ) - 1 := by push_cast; ring
      rw [e, sub_add_cancel]
      exact ⟨down _ ih.1 ih.2, ih.1⟩
  funext i
  rcases Int.eq_nat_or_neg i with ⟨n, rfl | rfl⟩
  · exact (fw n).1
  · exact (bw n).1

/-- **Words and stackings** (the construction of the ice entry): for every word `x` and every two different first positions,
there is exactly one stacking with these first positions whose letter word is `x`. -/
theorem stacking_of_word (x : ℤ → Bool) (a0 a1 : ZMod 3) (h01 : a0 ≠ a1) :
    ∃! a : ℤ → ZMod 3, IsStacking a ∧ a 0 = a0 ∧ a 1 = a1 ∧ ∀ i, letter a i = x i := by
  let fwd : ℕ → ZMod 3 × ZMod 3 := fun n => Nat.rec (a0, a1)
    (fun n pr => (pr.2, nxt pr.1 pr.2 (x ((n : ℤ) + 1)))) n
  let bwd : ℕ → ZMod 3 × ZMod 3 := fun n => Nat.rec (a0, a1)
    (fun n pr => (nxt pr.2 pr.1 (x (-(n : ℤ))), pr.1)) n
  have fwd_succ : ∀ n, fwd (n + 1) = ((fwd n).2, nxt (fwd n).1 (fwd n).2 (x ((n : ℤ) + 1))) := fun _ => rfl
  have bwd_succ : ∀ n, bwd (n + 1) = (nxt (bwd n).2 (bwd n).1 (x (-(n : ℤ))), (bwd n).1) := fun _ => rfl
  have fwd_ne : ∀ n, (fwd n).1 ≠ (fwd n).2 := by
    intro n; induction n with
    | zero => exact h01
    | succ n ih => rw [fwd_succ]; exact (nxt_ne _ _ _ ih).symm
  have bwd_ne : ∀ n, (bwd n).1 ≠ (bwd n).2 := by
    intro n; induction n with
    | zero => exact h01
    | succ n ih => rw [bwd_succ]; exact nxt_ne _ _ _ (Ne.symm ih)
  let a : ℤ → ZMod 3 := fun i => match i with
    | Int.ofNat n => (fwd n).1
    | Int.negSucc n => (bwd (n + 1)).1
  have aN : ∀ n : ℕ, a n = (fwd n).1 := fun _ => rfl
  have aN1 : ∀ n : ℕ, a ((n : ℤ) + 1) = (fwd n).2 := fun n => by
    have : ((n : ℤ) + 1) = ((n + 1 : ℕ) : ℤ) := by push_cast; ring
    rw [this]
  have aZ : ∀ n : ℕ, a (-(n : ℤ)) = (bwd n).1 := by
    intro n; cases n with
    | zero => rfl
    | succ n => rfl
  have aZ1 : ∀ n : ℕ, a (-(n : ℤ) + 1) = (bwd n).2 := by
    intro n; cases n with
    | zero => rfl
    | succ n =>
      have : (-((n + 1 : ℕ) : ℤ) + 1) = -(n : ℤ) := by push_cast; ring
      rw [this, aZ]
  have stack : IsStacking a := by
    intro i
    rcases Int.eq_nat_or_neg i with ⟨n, rfl | rfl⟩
    · rw [aN1, aN]; exact (fwd_ne n).symm
    · rw [aZ1, aZ]; exact (bwd_ne n).symm
  have letterNeg : ∀ n : ℕ, letter a (-(n : ℤ)) = x (-(n : ℤ)) := by
    intro n
    unfold letter
    have e1 : -(n : ℤ) - 1 = -((n + 1 : ℕ) : ℤ) := by push_cast; ring
    rw [e1, aZ (n + 1), aZ1 n, bwd_succ]
    exact nxt_letter' _ _ _ (bwd_ne n)
  have letterPos : ∀ n : ℕ, letter a ((n : ℤ) + 1) = x ((n : ℤ) + 1) := by
    intro n
    unfold letter
    have e1 : (n : ℤ) + 1 + 1 = ((n + 1 : ℕ) : ℤ) + 1 := by push_cast; ring
    rw [add_sub_cancel_right, e1, aN1 (n + 1), aN n, fwd_succ]
    exact nxt_letter _ _ _ (fwd_ne n)
  have letters : ∀ i, letter a i = x i := by
    intro i
    rcases Int.eq_nat_or_neg i with ⟨n, rfl | rfl⟩
    · cases n with
      | zero => simpa using letterNeg 0
      | succ n => push_cast; exact letterPos n
    · exact letterNeg n
  refine ⟨a, ⟨stack, rfl, rfl, letters⟩, fun c ⟨hc, c0, c1, hcl⟩ => ?_⟩
  exact stacking_unique c a hc stack (by rw [c0]) (by rw [c1]) (fun i => by rw [hcl, letters])

/-- Control: the in-plane keep cannot be dropped (one site of layer 0 shifted: steps and cell types still fit). -/
theorem needs_inplane_keep :
    ∃ (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool),
      (∀ i p, pos (i + 1) p ≠ pos i p) ∧ (∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) ∧
      ¬ ∃ a : ℤ → ZMod 3, ∀ i p, pos i p = a i := by
  refine ⟨fun i p => (i : ZMod 3) + (if p = 0 then 1 else 0), fun i p => decide
    ((((i - 1 : ℤ) : ZMod 3) + (if p = 0 then 1 else 0)) = (((i + 1 : ℤ) : ZMod 3) + (if p = 0 then 1 else 0))),
    fun i p => ?_, fun i p => rfl, ?_⟩
  · push_cast; intro h
    have : (1 : ZMod 3) = 0 := by linear_combination h
    exact absurd this (by decide)
  · rintro ⟨a, ha⟩
    have h1 := ha 0 0
    have h2 := ha 0 (1, 0)
    simp at h1 h2
    rw [← h2] at h1
    exact absurd h1 (by decide)

/-- Control: the between-layer step cannot be dropped (all layers over one position: in-plane keep and cell types fit, but
no stacking). -/
theorem needs_step :
    ∃ (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool),
      (∀ i p q, tri p q → pos i p = pos i q) ∧ (∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) ∧
      ¬ ∃ a : ℤ → ZMod 3, IsStacking a ∧ ∀ i p, pos i p = a i := by
  refine ⟨fun _ _ => 0, fun _ _ => true, fun _ _ _ _ => rfl, fun _ _ => rfl, ?_⟩
  rintro ⟨a, ha, hp⟩
  have h1 := hp 1 0
  have h0 := hp 0 0
  exact ha 0 (by simp only [zero_add]; rw [← h1, ← h0])

/-- Control (abstract): without the in-plane keep a layer can mix values. -/
theorem no_keep_mixed : ∃ τ : ℤ → Bool → Bool, ¬ ∃ x : ℤ → Bool, ∀ i p, τ i p = x i := by
  refine ⟨fun _ p => p, ?_⟩
  rintro ⟨x, hx⟩
  have h1 := hx (0 : ℤ) true
  have h2 := hx (0 : ℤ) false
  rw [← h1] at h2
  exact Bool.noConfusion h2

/-- Of the four matchings (`r ∈ {0, 2}`, either `s`), the dot admits exactly those with `r = 2`. -/
theorem dot_fits_iff (r : Fin 4) (s : Bool) (hr : r = 0 ∨ r = 2) : dotFits r s ↔ r = 2 := by
  rcases hr with rfl | rfl <;> cases s <;> decide

/-- The dot never admits a matching together with its half-turn (the matching followed by `k ↦ k + 2`, which is `r ↦ r + 2`). -/
theorem dot_kills_half_turn (r : Fin 4) (s : Bool) : dotFits r s → ¬ dotFits (r + 2) s := by
  cases s <;> revert r <;> decide

end DictoMetal
