import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

namespace VerifiedNGraphHE.CKKSLazyLevelAlignment

/-!
Post-accumulation lazy CKKS rescaling (nGraph-HE).

Each ciphertext–plaintext channel product is scaled by `Δ * Δ`. Factoring that
common factor out of a `C`-term channel sum leaves the exact scaled dot product,
so one RNS rescale after the sum replaces one rescale per input channel.
-/

/-- Hoisting `Δ` out of a channel sum preserves the exact scaled dot product. -/
theorem hoisting_scale_outside_channel_sum_preserves_exact_scaled_dot_product
    {R : Type*} [CommRing R] {C : ℕ} (ct pt : Fin C → R) (Δ : R) :
    Finset.univ.sum (fun c => (ct c * Δ) * (pt c * Δ)) =
      (Finset.univ.sum (fun c => ct c * pt c)) * (Δ * Δ) := by
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl (fun c _ => by ring)

/-- Input channels of the reference convolution. -/
def convInputChannels : Nat := 64

/-- Rescales when each channel product is rescaled before the sum. -/
def eagerChannelRescales : Nat := convInputChannels

/-- Rescales when the common scale is removed once after the channel sum. -/
def hoistedRescales : Nat := 1

/-- One post-sum rescale replaces `64` per-channel rescales (`64 / 1 = 64`). -/
theorem hoisted_rescale_cuts_64_channel_conv_rescales_by_64x :
    eagerChannelRescales / hoistedRescales = 64 := by
  decide

/-- The cut equals the input-channel count: `64` eager rescales, one hoisted rescale. -/
lemma hoisted_rescale_factor_equals_input_channel_count :
    eagerChannelRescales = convInputChannels ∧
      hoistedRescales = 1 ∧
        eagerChannelRescales / hoistedRescales = convInputChannels := by
  decide

end VerifiedNGraphHE.CKKSLazyLevelAlignment
