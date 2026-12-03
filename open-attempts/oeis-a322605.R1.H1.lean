import OMAReductions.R_oeis_a322605_R1
import Mathlib

-- Step oeis-a322605.R1.H1. Compute the first 15 Ulam numbers (1,2,3,4,6,8,11,13,16,18,26,28,36,38,47) from the
-- definition (each next value is an IsLeast certificate checked by decide), prove in general that the next
-- Ulam number exceeds the current largest (the sum of the two largest has exactly one representation), so
-- IsUlam x for x <= 46 is membership in that list; then a finite check for k <= 44.
-- NOT run through tools/oma.sh check: reductions/oeis-a322605.R1.lean is not on the fork's main. Compiled with
-- lake env lean against the definitions of statements/oeis-a322605.lean inlined; assumes H1 uses that P.

namespace OMA.Ulam
open OMA.S_oeis_a322605

theorem next_eq (l : List ℕ) (v : ℕ) (h1 : l.headD 0 < v ∧ reps l v = 1)
    (h2 : ∀ p, p < v → ¬ (l.headD 0 < p ∧ reps l p = 1)) : next l = v := by
  unfold next
  apply le_antisymm
  · exact Nat.sInf_le h1
  · apply le_csInf ⟨v, h1⟩
    intro p hp
    by_contra hlt
    exact h2 p (not_le.mp hlt) hp

/-- the sum of the two largest entries of a strictly decreasing list has exactly one representation -/
theorem reps_top (a b : ℕ) (t : List ℕ) (hs : (a :: b :: t).Pairwise (· > ·)) :
    reps (a :: b :: t) (a + b) = 1 := by
  unfold reps
  rw [Finset.card_eq_one]
  refine ⟨(b, a), ?_⟩
  have hab : a > b := (List.pairwise_cons.mp hs).1 b (by simp)
  have hle : ∀ y ∈ a :: b :: t, y = a ∨ y ≤ b := by
    intro y hy
    rcases List.mem_cons.mp hy with h | h
    · left; exact h
    · right
      rcases List.mem_cons.mp h with h' | h'
      · exact h'.le
      · exact ((List.pairwise_cons.mp (List.pairwise_cons.mp hs).2).1 y h').le
  ext ⟨x, y⟩
  simp only [Finset.mem_filter, Finset.mem_product, List.mem_toFinset, Finset.mem_singleton,
    Prod.mk.injEq]
  constructor
  · rintro ⟨⟨hx, hy⟩, hxy, hsum⟩
    rcases hle y hy with h | h
    · subst h; exact ⟨by omega, rfl⟩
    · omega
  · rintro ⟨rfl, rfl⟩
    exact ⟨⟨by simp, by simp⟩, hab, by omega⟩

def Inv (l : List ℕ) : Prop :=
  l.Pairwise (· > ·) ∧ (∀ x ∈ l, 0 < x) ∧ ∃ a b t, l = a :: b :: t

theorem head_lt_next (l : List ℕ) (h : Inv l) : l.headD 0 < next l := by
  obtain ⟨hs, hpos, a, b, t, rfl⟩ := h
  have hb : 0 < b := hpos b (by simp)
  have hmem : (a + b) ∈ {p : ℕ | (a :: b :: t).headD 0 < p ∧ reps (a :: b :: t) p = 1} :=
    ⟨by simp; omega, reps_top a b t hs⟩
  exact (Nat.sInf_mem ⟨a + b, hmem⟩).1

theorem inv_step (l : List ℕ) (h : Inv l) : Inv (next l :: l) := by
  have hlt := head_lt_next l h
  obtain ⟨hs, hpos, a, b, t, rfl⟩ := h
  simp only [List.headD_cons] at hlt
  refine ⟨?_, ?_, next (a :: b :: t), a, b :: t, rfl⟩
  · rw [List.pairwise_cons]
    refine ⟨?_, hs⟩
    intro y hy
    rcases List.mem_cons.mp hy with h | h
    · subst h; exact hlt
    · exact lt_trans ((List.pairwise_cons.mp hs).1 y h) hlt
  · intro x hx
    rcases List.mem_cons.mp hx with h | h
    · subst h; omega
    · exact hpos x h

theorem inv_all : ∀ k, Inv (ulamL k) := by
  intro k
  induction k with
  | zero => exact ⟨by decide, by decide, 2, 1, [], rfl⟩
  | succ k ih => exact inv_step _ ih

theorem ulamL_succ (k : ℕ) : ulamL (k + 1) = next (ulamL k) :: ulamL k := rfl

theorem subset_succ (k : ℕ) : ∀ x ∈ ulamL k, x ∈ ulamL (k + 1) := by
  intro x hx; rw [ulamL_succ]; exact List.mem_cons_of_mem _ hx

theorem subset_le : ∀ i j, i ≤ j → ∀ x ∈ ulamL i, x ∈ ulamL j := by
  intro i j hij
  induction hij with
  | refl => exact fun x hx => hx
  | step _ ih => exact fun x hx => subset_succ _ x (ih x hx)

def L13 : List ℕ := [47, 38, 36, 28, 26, 18, 16, 13, 11, 8, 6, 4, 3, 2, 1]

theorem ulam13 : ulamL 13 = L13 := by
  have step : ∀ (l : List ℕ) (v : ℕ), (l.headD 0 < v ∧ reps l v = 1) →
      (∀ p, p < v → ¬ (l.headD 0 < p ∧ reps l p = 1)) → next l :: l = v :: l :=
    fun l v h1 h2 => by rw [next_eq l v h1 h2]
  have e0 : ulamL 0 = [2, 1] := rfl
  have e1 : ulamL 1 = [3, 2, 1] := by
    rw [ulamL_succ, e0]; exact step _ 3 (by decide) (by decide)
  have e2 : ulamL 2 = [4, 3, 2, 1] := by
    rw [ulamL_succ, e1]; exact step _ 4 (by decide) (by decide)
  have e3 : ulamL 3 = [6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e2]; exact step _ 6 (by decide) (by decide)
  have e4 : ulamL 4 = [8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e3]; exact step _ 8 (by decide) (by decide)
  have e5 : ulamL 5 = [11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e4]; exact step _ 11 (by decide) (by decide)
  have e6 : ulamL 6 = [13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e5]; exact step _ 13 (by decide) (by decide)
  have e7 : ulamL 7 = [16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e6]; exact step _ 16 (by decide) (by decide)
  have e8 : ulamL 8 = [18, 16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e7]; exact step _ 18 (by decide) (by decide)
  have e9 : ulamL 9 = [26, 18, 16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e8]; exact step _ 26 (by decide +kernel) (by decide +kernel)
  have e10 : ulamL 10 = [28, 26, 18, 16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e9]; exact step _ 28 (by decide +kernel) (by decide +kernel)
  have e11 : ulamL 11 = [36, 28, 26, 18, 16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e10]; exact step _ 36 (by decide +kernel) (by decide +kernel)
  have e12 : ulamL 12 = [38, 36, 28, 26, 18, 16, 13, 11, 8, 6, 4, 3, 2, 1] := by
    rw [ulamL_succ, e11]; exact step _ 38 (by decide +kernel) (by decide +kernel)
  rw [ulamL_succ, e12]; exact step _ 47 (by decide +kernel) (by decide +kernel)

theorem beyond : ∀ j, 47 ≤ (ulamL (13 + j)).headD 0 ∧ ∀ x ∈ ulamL (13 + j), x ∈ L13 ∨ 47 < x := by
  intro j
  induction j with
  | zero =>
    rw [Nat.add_zero, ulam13]
    exact ⟨by decide, fun x hx => Or.inl hx⟩
  | succ j ih =>
    have hlt := head_lt_next _ (inv_all (13 + j))
    rw [show 13 + (j + 1) = (13 + j) + 1 by omega, ulamL_succ]
    refine ⟨by simp only [List.headD_cons]; omega, ?_⟩
    intro x hx
    rcases List.mem_cons.mp hx with h | h
    · right; omega
    · exact ih.2 x h

theorem isUlam_small (x : ℕ) (hx : x ≤ 46) : IsUlam x ↔ x ∈ L13 := by
  constructor
  · rintro ⟨k, hk⟩
    rcases le_total k 13 with h | h
    · rw [← ulam13]; exact subset_le k 13 h x hk
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le h
      rcases (beyond j).2 x hk with h' | h'
      · exact h'
      · omega
  · intro h
    exact ⟨13, by rw [ulam13]; exact h⟩

theorem H1_proof : ∀ k : ℕ, k ≤ 44 →
    (P k ↔ k ∈ ({2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 17, 19, 24, 29, 34, 39, 44} : Finset ℕ)) := by
  intro k hk
  have hP : P k ↔ ((∃ u ∈ L13, k ≤ 2 * u ∧ u < k) ∧
      ∀ u ∈ L13, k ≤ 2 * u → u < k → (k - u) ∈ L13) := by
    unfold P
    constructor
    · rintro ⟨⟨u, hu, h1, h2⟩, hall⟩
      refine ⟨⟨u, (isUlam_small u (by omega)).mp hu, h1, h2⟩, ?_⟩
      intro u hu h1 h2
      exact (isUlam_small (k - u) (by omega)).mp
        (hall u ((isUlam_small u (by omega)).mpr hu) h1 h2)
    · rintro ⟨⟨u, hu, h1, h2⟩, hall⟩
      refine ⟨⟨u, (isUlam_small u (by omega)).mpr hu, h1, h2⟩, ?_⟩
      intro u hu h1 h2
      exact (isUlam_small (k - u) (by omega)).mpr
        (hall u ((isUlam_small u (by omega)).mp hu) h1 h2)
  rw [hP]
  have fin : ∀ k : Fin 45, (((∃ u ∈ L13, k.val ≤ 2 * u ∧ u < k.val) ∧
      ∀ u ∈ L13, k.val ≤ 2 * u → u < k.val → (k.val - u) ∈ L13) ↔
      k.val ∈ ({2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 17, 19, 24, 29, 34, 39, 44} : Finset ℕ)) := by
    decide +kernel
  exact fin ⟨k, by omega⟩

end OMA.Ulam

theorem OMA.solution : OMA.R_oeis_a322605_R1.H1 := OMA.Ulam.H1_proof
