-- Partial result for mo-214595 (not a hand-in; compiled locally with lake env lean). See LTS-REPORT-A.md.
import Mathlib

/-- If 10^(2^r0) = a in ZMod p and a^(2^d) = a, then 10^(2^(r0 + d*j)) = a for all j. -/
theorem OMA.cycle (p : ℕ) (a : ZMod p) (r0 d : ℕ) (h0 : (10 : ZMod p) ^ (2 ^ r0) = a)
    (hd : a ^ (2 ^ d) = a) : ∀ j : ℕ, (10 : ZMod p) ^ (2 ^ (r0 + d * j)) = a := by
  intro j
  induction j with
  | zero => simpa using h0
  | succ j ih =>
    have : 2 ^ (r0 + d * (j + 1)) = 2 ^ (r0 + d * j) * 2 ^ d := by
      rw [← pow_add]; ring_nf
    rw [this, pow_mul, ih, hd]

theorem OMA.dvd_of_cycle (p k : ℕ) (a : ZMod p) (r0 d : ℕ) (h0 : (10 : ZMod p) ^ (2 ^ r0) = a)
    (hd : a ^ (2 ^ d) = a) (hk : a + (k : ZMod p) = 0) (j : ℕ) :
    p ∣ 10 ^ 2 ^ (r0 + d * j) + k := by
  rw [← ZMod.natCast_eq_zero_iff]
  push_cast
  rw [OMA.cycle p a r0 d h0 hd j, hk]

/-- even r >= 2: 7 divides 10^(2^r) + 3 -/
theorem OMA.seven (j : ℕ) : 7 ∣ 10 ^ 2 ^ (2 + 2 * j) + 3 :=
  OMA.dvd_of_cycle 7 3 4 2 2 (by decide) (by decide) (by decide) j

/-- r = 4 + 3 j: 113 divides 10^(2^r) + 7 -/
theorem OMA.p113 (j : ℕ) : 113 ∣ 10 ^ 2 ^ (4 + 3 * j) + 7 :=
  OMA.dvd_of_cycle 113 7 106 4 3 (by decide) (by decide) (by decide) j

/-- r = 5 + 6 j: 19 divides 10^(2^r) + 3 -/
theorem OMA.p19 (j : ℕ) : 19 ∣ 10 ^ 2 ^ (5 + 6 * j) + 3 :=
  OMA.dvd_of_cycle 19 3 16 5 6 (by decide) (by decide) (by decide) j

/-- Partial result for mo-214595: any r with all four numbers prime is 0, 1, or 3 mod 6. -/
theorem OMA.partial (r : ℕ)
    (h : ∀ k ∈ ({1, 3, 7, 9} : Finset ℕ), (10 ^ 2 ^ r + k).Prime) : r = 0 ∨ r = 1 ∨ r % 6 = 3 := by
  have big : ∀ r : ℕ, 2 ≤ r → 113 < 10 ^ 2 ^ r := by
    intro r hr
    calc 113 < 10 ^ 2 ^ 2 := by norm_num
      _ ≤ 10 ^ 2 ^ r := Nat.pow_le_pow_right (by norm_num) (Nat.pow_le_pow_right (by norm_num) hr)
  by_contra hcon
  push_neg at hcon
  obtain ⟨h0, h1, h3⟩ := hcon
  have hr2 : 2 ≤ r := by omega
  have hb := big r hr2
  have key : ∀ p k : ℕ, k ∈ ({1, 3, 7, 9} : Finset ℕ) → 1 < p → p ≤ 113 → p ∣ 10 ^ 2 ^ r + k → False := by
    intro p k hk hp1 hp hdvd
    have hpr := h k hk
    rcases (Nat.dvd_prime hpr).mp hdvd with e | e <;> omega
  rcases Nat.even_or_odd r with ⟨m, hm⟩ | ⟨m, hm⟩
  · obtain ⟨j, hj⟩ : ∃ j, r = 2 + 2 * j := ⟨m - 1, by omega⟩
    exact key 7 3 (by decide) (by norm_num) (by norm_num) (hj ▸ OMA.seven j)
  · have hmod : r % 6 = 1 ∨ r % 6 = 5 := by omega
    rcases hmod with hm1 | hm5
    · obtain ⟨j, hj⟩ : ∃ j, r = 4 + 3 * j := ⟨(r - 4) / 3, by omega⟩
      exact key 113 7 (by decide) (by norm_num) (by norm_num) (hj ▸ OMA.p113 j)
    · obtain ⟨j, hj⟩ : ∃ j, r = 5 + 6 * j := ⟨(r - 5) / 6, by omega⟩
      exact key 19 3 (by decide) (by norm_num) (by norm_num) (hj ▸ OMA.p19 j)
