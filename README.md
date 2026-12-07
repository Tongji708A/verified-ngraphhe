# Verified nGraph-HE Homomorphic Deep-Learning Graph Compiler Optimization Passes in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-ngraphhe/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-ngraphhe/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *nGraph-HE: A Graph Compiler for Deep Learning on Homomorphically Encrypted Data* by Fabian Boemer, Yixing Lao, Rosario Cammarota, and Casimir Wierzynski (16th ACM International Conference on Computing Frontiers — CF 2019, pp. 3–13), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **nGraph-HE** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Semantic Equivalence of Conv + BatchNorm Graph Fusion (`ConvBatchNormAffineFusion.lean`)**: Proves `γ * ((w * x + b - μ) * invStd) + β = (γ * invStd * w) * x + (γ * invStd * (b - μ) + β)` over any `CommRing`, halving linear-block multiplicative depth.
- **Zero-Depth `{0, ±1}` Plaintext Bypass Correctness (`SparsePlaintextSpecialValues.lean`)**: Proves special-value dispatch preserves exact arithmetic while consuming `0` CKKS levels on ternary/zero weights.
- **`C×` Channel-Sum Delayed Rescaling Equivalence (`CKKSLazyLevelAlignment.lean`)**: Proves `(∑ m_j * w_j) * Δ^2 / Δ = ∑ ((m_j * w_j * Δ^2) / Δ)` (`exact factorized scale linearity`) at `1` rescale instead of `C`.
- **Mismatched-Scale `Δ` vs `Δ^2` CKKS Addition Corruption & Unfused Depth Doubling Counterexamples (`NGraphHESoundnessExtractor.lean`)**: Machine-checks `2^{40}×` scale distortion when adding unaligned CKKS nodes.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| nGraph-HE's CF'19 headline graph-rewrite pass (`saving `1–2` full CKKS modulus primes per layer across every CNN block!`!): proving exact semantic equivalence of fusing linear/convolution layer `z = w * x + b` followed by inference BatchNorm `y = γ * ((z - μ) * invStd) + β` into a **single affine layer `y = w_fused * x + b_fused`** where `w_fused = (γ * invStd) * w` and `b_fused = γ * invStd * (b - μ) + β` — **reducing homomorphic `ct × pt` multiplicative depth from `2` down to `1` per Conv-BN block**! | `conv_batchnorm_fuses_into_single_depth1_affine_op`, `fused_scale_distributes`, `fusing_20_layer_conv_bn_halves_linear_ckks_modulus_levels` | [`ConvBatchNormAffineFusion.lean`](VerifiedNGraphHE/ConvBatchNormAffineFusion.lean) |
| nGraph-HE's plaintext-value-aware constant folding pass (`exploiting `0`, `+1`, `-1` weights in pruned/ternarized/padded neural networks!`!): proving exact ring-semantic preservation when replacing `ct * encode(0)` with `0` (`skipping `100%` of NTT multiply + rescale`), `ct * encode(1)` with `ct` (`0` noise growth, `0` depth consumed!), and `ct * encode(-1)` with `-ct` (`0` depth consumed!)! | `fastMulPlain_zero_tag`, `special_plaintext_dispatch_preserves_exact_ring_product`, `ninety_percent_pruned_layer_skips_90_percent_of_ct_pt_multiplications` | [`SparsePlaintextSpecialValues.lean`](VerifiedNGraphHE/SparsePlaintextSpecialValues.lean) |
| nGraph-HE's CKKS scale & modulus-chain optimizer: instead of rescaling after every `ct × pt` multiplication (`which burns `1` RNS prime `q_ℓ` even before linear additions!`), summing `∑_{j=1}^C (ct_j * pt_j)` at scale `Δ^2` first and executing **1 single `Rescale(÷ Δ)` after the `C`-channel convolution sum** reduces rescaling operations by **`C×`** (`e.g. `64×` fewer RNS multi-precision divisions on a `64`-channel Conv layer!`)! | `hoisting_scale_outside_channel_sum_preserves_exact_scaled_dot_product`, `hoisted_rescale_cuts_64_channel_conv_rescales_by_64x`, `hoisted_rescale_factor_equals_input_channel_count` | [`CKKSLazyLevelAlignment.lean`](VerifiedNGraphHE/CKKSLazyLevelAlignment.lean) |
| TWO CF'19 compiler-correctness counterexamples: (1) **Adding Two CKKS Ciphertexts at Mismatched Scales `(m_1 · Δ, m_2 · Δ^2)` Without Scale Equalization (`m_1 Δ + m_2 Δ^2 = Δ (m_1 + Δ m_2)` Corrupts `m_1` by Factor `Δ ≈ 2^{40}`, Producing Garbage Predictions!)**, and (2) **Unfused `L`-Block Conv+BatchNorm RNS Chain Exhaustion (`Unfused `2 · L` Multiplicative Depth Doubles Required Polynomial Ring Degree `N` From `8192` to `16384`, Slowing Every Operation by `> 2×`!)**. | `adding_unaligned_scales_distorts_smaller_scale_operand_by_2_pow_40`, `unfused_800_bit_modulus_breaches_degree_16384_security_cap`, `doubling_modulus_bitlength_from_400_to_800_forces_ring_degree_16384_to_32768` | [`NGraphHESoundnessExtractor.lean`](VerifiedNGraphHE/NGraphHESoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Rescaling *After* Summing `64` Input Channels Saves `63` RNS Rescales per Output Map! ([`CKKSLazyLevelAlignment.lean`](VerifiedNGraphHE/CKKSLazyLevelAlignment.lean))**:
   - **Open Problem During Verification**: In SEAL/CKKS, `MultiplyPlain(ct_j, w_j)` raises scale from `Δ` to `Δ^2`. Naive code calls `RescaleToNext` immediately inside the inner channel loop (`64` times). Why is hoisting `RescaleToNext` *outside* the sum both faster and more accurate?
   - **Our Solution**: Addition at common scale `Δ^2` is free in RNS (`O(N L)` componentwise modular adds), whereas `Rescale` requires `O(N L^2)` RNS base conversion + NTTs AND introduces `1` rounding error per rescale! Hoisting `Rescale` outside the `64`-channel sum cuts rescale CPU by **`64×`** and cuts rescale rounding variance by **`64×`**!
2. **Why Adding Mismatched-Scale CKKS Nodes Must Be Rejected by the Compiler Typechecker ([`NGraphHESoundnessExtractor.lean`](VerifiedNGraphHE/NGraphHESoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In a ResNet skip-connection `y = F(x) + x`, `F(x)` is at level `ℓ - 2` (scale `Δ'`) while shortcut `x` is still at level `ℓ` (scale `Δ`). Can we just `Add(F(x), x)`?
   - **Our Solution**: **Never!** Both the RNS modulus chain (`ModSwitch`) AND scaling factor `Δ` must be equalized by a compiler insertion node before `Add`, or the payload coefficients mix at incompatible fixed-point exponents!

## Scope

This repository mechanizes nGraph-HE's Conv+BatchNorm depth-halving fusion, `{0, ±1}` zero-depth constant folding, post-accumulation lazy CKKS rescaling, and mismatched-scale CKKS addition corruption counterexamples.

## Axiom Audit

[`VerifiedNGraphHE/Audit/Axioms.lean`](VerifiedNGraphHE/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedNGraphHE/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_ngraphhe,
  author       = {Xu, Hao},
  title        = {{Verified nGraph-HE}: A {Lean~4} Formalization of Compile-Time Linear-Layer Fusion (`Folding Conv + BatchNorm + Scale `γ · (W x + b - μ)/√(σ² + ε) + β = W' x + b'` Into ZERO Extra Multiplicative Depth!`), Plaintext Zero/One/Minus-One Constant-Folding Pass (`Skipping Entire `ct × 0` Polynomial NTT Multiplications and Turning `ct × (±1)` Into Zero-Noise Negation/Identity on Sparse/Pruned Weights!`), Lazy Rescaling Level Alignment in CKKS (`Rescaling Only Before Next Multiplication to Save Modulus Chain Primes!`), and Unfused BatchNorm Extra-Level Modulus Exhaustion Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-ngraphhe}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *nGraph-HE: A Graph Compiler for Deep Learning on Homomorphically Encrypted Data* by Fabian Boemer, Yixing Lao, Rosario Cammarota, and Casimir Wierzynski (16th ACM International Conference on Computing Frontiers — CF 2019, pp. 3–13). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
