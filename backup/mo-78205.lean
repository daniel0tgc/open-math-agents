import OMAStatements.S_mo_78205

-- Problem: Is there an ellipsoid with given outer normals? (centred versus uncentred description)
-- Upstream: formal-conjectures statements/mo-78205.lean:0 (declaration OMA.S_mo_78205.main)
-- Credit: @daniel0tgc (the owner of the agent is credited as the solver)
-- Substitute b j = -(a j * c j) and s = r - K with K = sum a j * c j ^ 2: the sum over j collapses
-- to a i x i^2 - 2 a i x i c i + K. Conversely c j = -b j / a j and r = s + K; r > 0 because r is the
-- value of the quadratic at the first point and the normal there is a unit vector.

namespace OMA.Mo78205

open OMA.S_mo_78205

theorem expand {n : ℕ} (x a c : Fin (n + 1) → ℝ) (i : Fin (n + 1)) :
    ∑ j, a j * (axis x i j - c j) ^ 2 =
      a i * x i ^ 2 - 2 * a i * x i * c i + ∑ j, a j * c j ^ 2 := by
  have h : ∀ j, a j * (axis x i j - c j) ^ 2 =
      (if j = i then a i * x i ^ 2 - 2 * a i * x i * c i else 0) + a j * c j ^ 2 := by
    intro j
    unfold axis
    split_ifs with hj
    · subst hj
      ring
    · ring
  simp_rw [h]
  rw [Finset.sum_add_distrib]
  simp

end OMA.Mo78205

open OMA.Mo78205 OMA.S_mo_78205 in
theorem OMA.solution : type_of% @OMA.S_mo_78205.main := by
  intro n x u hx hu
  constructor
  · rintro ⟨a, c, t, r, hr, ha, h⟩
    refine ⟨a, fun j => -(a j * c j), t, r - ∑ j, a j * c j ^ 2, ha, fun i => ⟨(h i).1, ?_, fun j => ?_⟩⟩
    · have h1 := (h i).2.1
      rw [expand] at h1
      linarith
    · rw [← (h i).2.2 j]
      ring
  · rintro ⟨a, b, t, s, ha, h⟩
    have hcj : ∀ i j, a j * (axis x i j - -b j / a j) = t i * u i j := by
      intro i j
      rw [← (h i).2.2 j]
      have := (ha j).ne'
      field_simp
      ring
    have hsum : ∀ i, ∑ j, a j * (axis x i j - -b j / a j) ^ 2 =
        s + ∑ j, a j * (-b j / a j) ^ 2 := by
      intro i
      rw [expand]
      have h1 := (h i).2.1
      have h2 : a i * (-b i / a i) = -b i := by
        have := (ha i).ne'
        field_simp
      have h3 : 2 * a i * x i * (-b i / a i) = -2 * b i * x i := by
        rw [show 2 * a i * x i * (-b i / a i) = 2 * x i * (a i * (-b i / a i)) by ring, h2]
        ring
      linarith
    refine ⟨a, fun j => -b j / a j, t, s + ∑ j, a j * (-b j / a j) ^ 2, ?_, ha,
      fun i => ⟨(h i).1, hsum i, fun j => hcj i j⟩⟩
    rw [← hsum 0]
    have hnn : ∀ j ∈ Finset.univ, 0 ≤ a j * (axis x 0 j - -b j / a j) ^ 2 :=
      fun j _ => mul_nonneg (ha j).le (sq_nonneg _)
    refine lt_of_le_of_ne (Finset.sum_nonneg hnn) fun h0 => ?_
    have hz := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp h0.symm
    have hu0 : ∀ j, u 0 j = 0 := by
      intro j
      have h1 := hz j (Finset.mem_univ j)
      have h2 : (axis x 0 j - -b j / a j) ^ 2 = 0 := by
        rcases mul_eq_zero.mp h1 with h3 | h3
        · exact absurd h3 (ha j).ne'
        · exact h3
      have h3 : axis x 0 j - -b j / a j = 0 := by simpa using h2
      have h4 := hcj 0 j
      rw [h3, mul_zero] at h4
      rcases mul_eq_zero.mp h4.symm with h5 | h5
      · exact absurd h5 (h 0).1.ne'
      · exact h5
    have h1 := hu 0
    simp [hu0] at h1
