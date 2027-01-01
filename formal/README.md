# `formal/` — Lean 4 Formal Algebraic Verification Companion

Compile-time mathematical proof companion for `star-schur`. Lean 4 is **not** a runtime dependency of the Go library; it formally proves the exact algebraic contracts that guarantee our Go elimination and streaming algorithms are sound, and ships an exact 17-rig differential oracle (`dgs-oracle`) tested against Go via `pgregory.net/rapid`.

> **Legacy naming note:** The Lean namespace (`DGS`) and oracle executable (`dgs-oracle`) retain their original prefix from the parent `distributed-graph-solvers` extraction.

## Quickstart

Requires [`elan`](https://github.com/leanprover/elan) (Lean 4 version manager). The exact toolchain is pinned in [`lean-toolchain`](lean-toolchain) with `autoImplicit = false` in [`lakefile.toml`](lakefile.toml).

```bash
make lean-install    # install elan, pinned Lean 4 toolchain, and prebuilt Mathlib cache (~5-7 GiB)
make verify-formal   # build proofs + dgs-oracle, check math-toolbox sync, and run Go rapid differential tests
```

## Module Map (Programmer-Friendly Trust Surface)

| Lean Module | Classical Math Name | Go Surface Certified | What It Proves |
| :--- | :--- | :--- | :--- |
| [`DGS/StarSemiring.lean`](DGS/StarSemiring.lean) | **Closed / Star-Semiring & Conway Semiring** (Lehmann 1977; Conway 1971) | [`semiring/semiring.go`](../semiring/semiring.go), [`reducer/guards.go`](../reducer/guards.go) | `StarSemiring` contract with explicit `isConvergent` guard, `ConwayStarSemiring` (`star_sum`, `star_product`), and `StarSemiring.toMathlibSemiring` bridge |
| [`DGS/SemiringCatalog.lean`](DGS/SemiringCatalog.lean) | **Tropical, Bottleneck, Probability, Eisner Expectation, Bounded Distributive Lattice, ShortLex, Product, Lexicographic & Dual-Number (`K[ε]/(ε²)`) Rigs** | [`semiring/`](../semiring/README.md) (`boolean`, `field`, `tropical`, `bottleneck`, `maxproduct`, `sumproduct`, `expectation`, `divisibility`, `shortlex`, `product`, `lexicographic`, `dual`, `second_order_expectation`), [`T-13`](../docs/math-toolbox.md), [`C-20`](../docs/falsifiable-claims.md) | Concrete `StarSemiring`/`ConwayStarSemiring` instances + generic combinators (`productSemiring`, `dualStarSemiring`, `dualConway`) + proof that `Lexicographic[Bottleneck, TropicalMinPlus]` violates left-distributivity |
| [`DGS/BlockStar2x2.lean`](DGS/BlockStar2x2.lean) | **Lehmann–Conway 2×2 Block Kleene-Star Closure** | [`semiring/schur.go`](../semiring/schur.go) (`Star2x2`), [`T-04`](../docs/math-toolbox.md), [`C-12`](../docs/falsifiable-claims.md) | Both left (`D* = I ⊕ D ⊗ D*`) and right (`D* = I ⊕ D* ⊗ D`) 2×2 Kleene-star unfolding without idempotent `⊕` or commutative `⊗`, decomposed into 4 per-entry lemmas each + strictly convergent cycle double-counting counterexample |
| [`DGS/BlockElimination.lean`](DGS/BlockElimination.lean) | **Crabtree–Haynsworth Quotient Property (1969) & Elimination-Order Invariance** | [`reducer/working_matrix.go`](../reducer/working_matrix.go), [`C-03`](../docs/falsifiable-claims.md) | `eliminate_two_nodes_equals_two_single_steps` (2×2 block step = two 1×1 steps via 5 named walk families) and `eliminate_one_node_is_order_invariant` over `ConwayStarSemiring` |
| [`DGS/FundamentalForm.lean`](DGS/FundamentalForm.lean) | **Meyer Stochastic Complement, Kron Reduction, Neumann Series, Banachiewicz–Schur & Kemeny–Snell Sojourn** | [`reducer/leaves.go`](../reducer/leaves.go#L138-L164), [`reducer/reducer.go`](../reducer/reducer.go) | Scale-invariant Frobenius conditioning (`T-01`), Fundamental Form recovery + DAG nilpotent inverse + stochastic complement (`T-02`), survival conditioning in `[0, 1]` (`T-03`), Kron zero row sums, Gaussian precision-block Schur inverse (`T-07`), and unique non-negative expected sojourn (`T-10`) |
| [`DGS/ScatterGather.lean`](DGS/ScatterGather.lean) | **Block-Diagonal Closure/Inverse Separability, Schur Additivity & Streaming Delta Equivalence** | [`reducer/semiring_scatter.go`](../reducer/semiring_scatter.go), [`AuditSubdomainBoundaries`](../reducer/reducer.go#L64), [`streaming/coordinator.go`](../streaming/coordinator.go), [`C-08`](../docs/falsifiable-claims.md), [`T-12`](../docs/math-toolbox.md) | Derives block-diagonal closure & inverse from zero backdoor edges (`block_diagonal_star_unfolds`, `block_diagonal_inv`), proves scatter-gather equals monolithic elimination over any `DGS.StarSemiring`, proves concrete 2×2 backdoor divergence, and proves incremental streaming delta updates equal full re-summation (`streaming_delta_update_equals_full_resum`) |
| [`DGS/HierarchicalCompose.lean`](DGS/HierarchicalCompose.lean) | **Separator-Aware Quotient Property (Nested Dissection / Hierarchical Schur)** | [`reducer/compose.go`](../reducer/compose.go), [`reducer/hierarchical_test.go`](../reducer/hierarchical_test.go) | Zero-edge filtering invariance, separator-aware 2-level hierarchical equivalence (`level1_eliminates_separated_internal_without_bus`), and real 3-node self-loop preservation counterexample |
| [`DGS/Oracle.lean`](DGS/Oracle.lean) (`dgs-oracle`) | **Exact 17-Rig Rational/Boolean/Lattice Differential Oracle** | [`reducer/lean_oracle_test.go`](../reducer/lean_oracle_test.go), [`reducer/lean_oracle_catalog_test.go`](../reducer/lean_oracle_catalog_test.go), [`Makefile`](../Makefile) (`verify-formal`) | Guarded `O(k · n²)` exact JSON oracle covering 17 modes (`tropical_min_plus`, `tropical_max_plus`, `bottleneck`, `max_product`, `sum_product`, `boolean`, `divisibility`, `dual_divisibility`, `shortlex`, `expectation`, `second_order_expectation`, `dual`, `vector_dual4`, `product`, `lexicographic`, `markov_absorbing`, `equilibrium_linear_schur`) differential-tested against Go via `rapid` |

## What Is Formally Verified vs. Empirically Tested

| Property | Where Verified | Notes / Boundary |
| :--- | :--- | :--- |
| Scalar semiring axioms (`Boolean`, `LinearField`, `TropicalMinPlus`, `TropicalMaxPlus`, `Bottleneck`, `MaxProduct`, `SumProduct`, `Expectation`, `Divisibility`, `DualDivisibility`, `ShortLex`, `Product`, `Lexicographic[MinPlus, MinPlus]`, `Dual[T]`, `VectorDual4[T]`, `SecondOrderExpectation`) | Lean 4 (`SemiringCatalog.lean`) | Exact over `ℚ` / `ℕ` / `Bool` / explicit `inductive` types (zero floating-point rounding) |
| `Regexp` & `Provenance` string semirings | Go `rapid` + [`C-15`](../docs/falsifiable-claims.md) | `Regexp` is a `ConwayStarSemiring` modulo regular-language equivalence; `Provenance` with `Star("1")="1"` is a `StarSemiring` only under idempotent/absorptive provenance (acyclic semiring for non-idempotent `ℕ[X]`) |
| `Log` semiring (`log-sum-exp`) | Go `rapid` + [`T-09`](../docs/math-toolbox.md) | Transcendental `exp`/`log` isomorphism to `SumProduct` (`ℝ≥0`); tested numerically for underflow |
| 2×2 block Kleene star, elimination-order invariance & streaming delta equivalence | Lean 4 (`BlockStar2x2.lean`, `BlockElimination.lean`, `ScatterGather.lean`) | Order invariance requires `ConwayStarSemiring` (`star_sum`, `star_product`); streaming delta fast-path requires `SubtractiveSemiring` |
| `StateReducer` IEEE-754 rounding & `kappa_F` threshold | Go `rapid` + `dgs-oracle` differential tests | Lean verifies exact algebra; `lean_oracle_test.go` and `lean_oracle_catalog_test.go` bridge Lean exact `ℚ` to Go `float64` within `1e-9` |

## Lean 4 for Go Engineers (Cheat Sheet)

If you read Go daily and are opening `.lean` files for the first time:

| Lean Syntax | Go Mental Model | Why It Appears Here |
| :--- | :--- | :--- |
| `structure StarSemiring (α : Type u)` | Generic `interface` / `struct` (`Semiring[T]`) plus law proofs | Bundles operations and proof obligations together |
| `inductive TropicalMinPlusValue \| posInf \| finite (val : ℚ)` | Tagged union / algebraic enum (`+Inf` vs finite rational) | Avoids floating-point `NaN`/`Inf` ambiguity in exact proofs |
| `[Fintype k] [DecidableEq k]` | Finite index set `0..k-1` with `==` comparison | Required by Mathlib `Matrix` sums (`∑ i, ...`) and identity `1` |
| `Sum k1 k2` | Tagged union of subdomain `Y1` indices and subdomain `Y2` indices | Used in `ScatterGather.lean` instead of `k1 ⊕ k2` to avoid confusion with semiring `⊕` |
| `A *ᵥ v` | Matrix-vector multiplication (`A * v`) | Used in Kron (`L *ᵥ 1 = 0`), Markov (`P *ᵥ 1 = 1`), and Sojourn (`(I - P_YY) *ᵥ t = s`) |
| `ℚ` division (`0⁻¹ = 0`) | Total function in Mathlib (no panic on divide-by-zero) | Why `isConvergent` in `StarSemiring.lean` and explicit `1 - a == 0` guards in `Oracle.lean` are mandatory! |
| `rw [h]` / `simp only [...]` | Substitute equation `h` / apply targeted algebraic rewrite rules | Steps inside `calc` chains read top-to-bottom like textbook algebra |
| `ring` / `abel` / `linarith` / `field_simp` / `norm_num` | Automated decision procedures for polynomials, addition, linear inequalities, fractions, and concrete rational arithmetic | Discharges routine algebra without hand-written boilerplate |
