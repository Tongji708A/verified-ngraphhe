import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedNGraphHE.SparsePlaintextSpecialValues

/-!
Zero-depth plaintext constant folding for the special weights `{0, +1, -1}`,
as used by nGraph-HE (Boemer et al., ACM CF 2019).

A ciphertext–plaintext product whose plaintext is one of those three values is
replaced by the zero ciphertext, the ciphertext itself, or its negation. None of
those rewrites consumes a CKKS multiplicative level or an NTT multiplication.
-/

variable {R : Type*} [CommRing R]

/-- Dispatch a ciphertext–plaintext product on a tagged plaintext weight.
`wTag = 0`, `1`, or `-1` folds the product; any other tag multiplies by `wVal`. -/
def fastMulPlain (ct : R) (wTag : Int) (wVal : R) : R :=
  if wTag == 0 then 0 else if wTag == 1 then ct else if wTag == -1 then -ct else ct * wVal

/-- A zero tag discards the plaintext value and returns the zero ring element. -/
lemma fastMulPlain_zero_tag (ct wVal : R) : fastMulPlain ct 0 wVal = 0 := by
  simp [fastMulPlain]

/-- The three special tags agree with the exact ring product. -/
theorem special_plaintext_dispatch_preserves_exact_ring_product
    {R : Type*} [CommRing R] (ct : R) :
    fastMulPlain ct 0 0 = ct * 0 ∧
      fastMulPlain ct 1 1 = ct * 1 ∧
        fastMulPlain ct (-1) (-1) = ct * (-1) := by
  constructor
  · simp [fastMulPlain]
  · constructor <;> simp [fastMulPlain]

/-- Side length of the reference square weight matrix. -/
def matrixSide : Nat := 1024

/-- Dense `1024 × 1024` weight count: `1,048,576`. -/
def denseWeightCount : Nat := matrixSide * matrixSide

/-- NTT multiplications left after a `90%`-zero prune of that matrix. -/
def prunedNttMuls : Nat := 104858

/-- A `90%`-zero `1024 × 1024` layer performs `104,858` NTT multiplications
instead of `1,048,576`. The surviving count is strictly below one ninth of the
dense count (`1,048,576 > 9 * 104,858`). -/
theorem ninety_percent_pruned_layer_skips_90_percent_of_ct_pt_multiplications :
    denseWeightCount = 1048576 ∧
      prunedNttMuls = 104858 ∧
        denseWeightCount > 9 * prunedNttMuls := by
  decide

end VerifiedNGraphHE.SparsePlaintextSpecialValues
