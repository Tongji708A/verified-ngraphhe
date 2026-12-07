namespace VerifiedNGraphHE.NGraphHESoundnessExtractor

/-!
Two CF'19 compiler counterexamples for nGraph-HE.

* Mismatched CKKS scales: adding a scale-`Δ` encoding to a scale-`Δ²` encoding
  and decoding by `Δ²` erases the smaller operand, because integer division by
  `Δ = 2 ^ 40` drops it. Multiplying that operand by `Δ` first restores `5 + 3`.
* Unfused ResNet modulus growth: an `800`-bit ciphertext modulus exceeds the
  `128`-bit security cap `log₂ Q ≤ 438` at ring degree `16384`, while `400` bits
  still fits. Degree `32768` raises the cap to `881` and accepts `800` bits.
-/

/-- Scale `Δ = 2 ^ 40`. -/
def deltaScale : Nat := 2 ^ 40

/-- Message encoded at scale `Δ`. -/
def messageAtDelta : Nat := 5

/-- Message encoded at scale `Δ ^ 2`. -/
def messageAtDeltaSq : Nat := 3

/-- Naive sum of unaligned encodings, decoded by integer division by `Δ ^ 2`,
equals only the larger-scale message. The scale-`Δ` summand is erased, and the
result is not `5 + 3`. Aligning the first operand by an extra factor of `Δ`
decodes to `8 = 5 + 3`. The alignment factor is exactly `2 ^ 40`. -/
theorem adding_unaligned_scales_distorts_smaller_scale_operand_by_2_pow_40 :
    deltaScale = 2 ^ 40 ∧
      (messageAtDelta * deltaScale + messageAtDeltaSq * deltaScale ^ 2) / deltaScale ^ 2 =
        messageAtDeltaSq ∧
        (messageAtDelta * deltaScale + messageAtDeltaSq * deltaScale ^ 2) / deltaScale ^ 2 ≠
          messageAtDelta + messageAtDeltaSq ∧
          (messageAtDelta * deltaScale) / deltaScale ^ 2 = 0 ∧
            (messageAtDelta * deltaScale * deltaScale + messageAtDeltaSq * deltaScale ^ 2) /
                deltaScale ^ 2 =
              8 ∧
              (messageAtDelta * deltaScale * deltaScale + messageAtDeltaSq * deltaScale ^ 2) /
                  deltaScale ^ 2 =
                messageAtDelta + messageAtDeltaSq ∧
                deltaScale ^ 2 / deltaScale = 2 ^ 40 := by
  decide

/-- `128`-bit HE standard: maximum `log₂ Q` at ring degree `16384`. -/
def maxLogQAtDegree16384 : Nat := 438

/-- `128`-bit HE standard: maximum `log₂ Q` at ring degree `32768`. -/
def maxLogQAtDegree32768 : Nat := 881

/-- Bit length of a fused ResNet ciphertext modulus. -/
def fusedModulusBits : Nat := 400

/-- Bit length after unfused ResNet RNS modulus growth. -/
def unfusedModulusBits : Nat := 800

/-- At 128-bit security the unfused 800-bit modulus exceeds the degree-16384
cap of 438, while the fused 400-bit modulus still fits. -/
theorem unfused_800_bit_modulus_breaches_degree_16384_security_cap :
    unfusedModulusBits > maxLogQAtDegree16384 ∧
      fusedModulusBits ≤ maxLogQAtDegree16384 ∧
        unfusedModulusBits = 800 ∧
          fusedModulusBits = 400 ∧
            maxLogQAtDegree16384 = 438 := by
  decide

/-- Doubling the modulus from `400` bits to `800` bits stays inside the `438`-bit
cap at degree `16384` only for the fused modulus. The unfused modulus exceeds
that cap and fits the `881`-bit cap at degree `32768`, so the ring degree must
move from `16384` to `32768`. -/
theorem doubling_modulus_bitlength_from_400_to_800_forces_ring_degree_16384_to_32768 :
    unfusedModulusBits > maxLogQAtDegree16384 ∧
      fusedModulusBits ≤ maxLogQAtDegree16384 ∧
        unfusedModulusBits ≤ maxLogQAtDegree32768 ∧
          fusedModulusBits ≤ maxLogQAtDegree32768 ∧
            unfusedModulusBits = 800 ∧
              fusedModulusBits = 400 ∧
                maxLogQAtDegree16384 = 438 ∧
                  maxLogQAtDegree32768 = 881 := by
  decide

end VerifiedNGraphHE.NGraphHESoundnessExtractor
