import OMAReductions.R_mo_83550_R2
import Mathlib

-- Jordan's inequality after reducing x modulo the nearest integer.
theorem OMA.solution : OMA.R_mo_83550_R2.H2 := by
  intro x
  set n : ℤ := round x with hn
  set d : ℝ := x - (n : ℝ) with hd
  have hd2 : |d| ≤ 1 / 2 := abs_sub_round x
  have hx : Real.pi * x = Real.pi * d + (n : ℝ) * Real.pi := by rw [hd]; ring
  have hsin : |Real.sin (Real.pi * x)| = |Real.sin (Real.pi * d)| := by
    rw [hx, Real.sin_add_int_mul_pi, abs_mul]
    have : |((-1 : ℝ)) ^ n| = 1 := by
      rw [abs_zpow]; simp
    rw [this, one_mul]
  have habs : |Real.sin (Real.pi * d)| = Real.sin (Real.pi * |d|) := by
    rcases le_total 0 d with h | h
    · rw [abs_of_nonneg h]
      apply abs_of_nonneg
      apply Real.sin_nonneg_of_nonneg_of_le_pi (by positivity)
      have := abs_of_nonneg h
      nlinarith [Real.pi_pos]
    · rw [abs_of_nonpos h]
      have e : Real.pi * -d = -(Real.pi * d) := by ring
      rw [e, Real.sin_neg]
      apply abs_of_nonpos
      have h1 : 0 ≤ Real.sin (Real.pi * -d) := by
        apply Real.sin_nonneg_of_nonneg_of_le_pi (by nlinarith [Real.pi_pos])
        have := abs_of_nonpos h
        nlinarith [Real.pi_pos]
      rw [e, Real.sin_neg] at h1
      linarith
  rw [hsin, habs]
  have hJ := Real.mul_le_sin (x := Real.pi * |d|) (by positivity)
    (by nlinarith [Real.pi_pos, abs_nonneg d])
  have e : 2 / Real.pi * (Real.pi * |d|) = 2 * |d| := by
    field_simp
  rw [e] at hJ
  exact hJ
