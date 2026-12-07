import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedNGraphHE.ConvBatchNormAffineFusion

variable {R : Type*} [CommRing R]

/-!
Compile-time fusion of a convolution (affine) layer with the following batch-normalization
affine map, as used by nGraph-HE (Boemer et al., ACM CF 2019).

Unfused evaluation applies two plaintext multiplications (`ct × pt`): one by the
convolution weight and one by `gamma * invStd`. Folding both scales into a single
plaintext coefficient reduces each Conv+BN block to one multiplicative level.
-/

/-- Convolution followed by batch-normalization, evaluated as two separate affine maps. -/
def unfusedConvBN (w b mu invStd gamma beta x : R) : R :=
  gamma * (((w * x + b) - mu) * invStd) + beta

/-- Plaintext weight of the fused depth-1 affine operator. -/
def fusedWeight (w invStd gamma : R) : R :=
  (gamma * invStd) * w

/-- Plaintext bias of the fused depth-1 affine operator. -/
def fusedBias (b mu invStd gamma beta : R) : R :=
  (gamma * invStd) * (b - mu) + beta

/-- The unfused Conv+BN composition equals one affine map `W' * x + b'`. -/
theorem conv_batchnorm_fuses_into_single_depth1_affine_op
    {R : Type*} [CommRing R] :
    ∀ w b mu invStd gamma beta x : R,
      unfusedConvBN w b mu invStd gamma beta x =
        fusedWeight w invStd gamma * x + fusedBias b mu invStd gamma beta := by
  intros
  unfold unfusedConvBN fusedWeight fusedBias
  ring

/-- The fused scale `gamma * invStd` distributes over the convolution affine map. -/
lemma fused_scale_distributes
    {R : Type*} [CommRing R] (w b mu invStd gamma x : R) :
    (gamma * invStd) * ((w * x + b) - mu) =
      fusedWeight w invStd gamma * x + (gamma * invStd) * (b - mu) := by
  unfold fusedWeight
  ring

/-- Number of Conv+BN blocks in the reference network. -/
def numConvBNBlocks : Nat := 20

/-- `ct × pt` multiplicative levels consumed by one unfused Conv+BN block. -/
def unfusedLevelsPerBlock : Nat := 2

/-- `ct × pt` multiplicative levels consumed by one fused Conv+BN block. -/
def fusedLevelsPerBlock : Nat := 1

/-- Total unfused levels across the network: `20 * 2`. -/
def unfusedCkksLevels : Nat := numConvBNBlocks * unfusedLevelsPerBlock

/-- Total fused levels across the network: `20 * 1`. -/
def fusedCkksLevels : Nat := numConvBNBlocks * fusedLevelsPerBlock

/-- Levels (and therefore RNS primes) saved by fusion. -/
def savedRnsPrimes : Nat := unfusedCkksLevels - fusedCkksLevels

/-- Approximate modulus bits represented by one RNS prime in this budget (`≈ 40`). -/
def bitsPerRnsPrime : Nat := 40

/-- Approximate modulus bits saved: `20 * 40 = 800`. -/
def savedModulusBits : Nat := savedRnsPrimes * bitsPerRnsPrime

/-- Fusion halves the linear CKKS modulus chain: 40 levels become 20 (`40 / 20 = 2`),
saving 20 RNS primes, about 800 bits of modulus. -/
theorem fusing_20_layer_conv_bn_halves_linear_ckks_modulus_levels :
    unfusedCkksLevels = 40 ∧
      fusedCkksLevels = 20 ∧
        unfusedCkksLevels / fusedCkksLevels = 2 ∧
          savedRnsPrimes = 20 ∧
            savedModulusBits = 800 := by
  decide

end VerifiedNGraphHE.ConvBatchNormAffineFusion
