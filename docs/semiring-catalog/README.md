# Semiring Catalog (RFD Reference Cards)

Canonical per-rig specifications for every base rig (13) and composable combinator (4, plus 2 specialized dual aliases) in [`semiring/`](../../semiring/). Each card follows the [`feature_math_or_solver.md`](../../.github/ISSUE_TEMPLATE/feature_math_or_solver.md) contract (Plain-English Goal, Algebraic Contract, Known Numerical Hazards, Verified Primary References, Lean 4 Proof, and Guard).

Enforced 1:1 with `semiring/*.go` (plus path, guard, and DOI checks) by [`scripts/check_semiring_catalog.py`](../../scripts/check_semiring_catalog.py) (`make catalog-check` / `make catalog-links`).

## Base Rigs (13)

### Optimization

| Rig | Carrier (`T`) | Regime & Guard | Algebraic Laws | Lean 4 Proof | Card |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TropicalMinPlus` / `TropicalMaxPlus` | `float64` | **Guarded:** `TropicalMinPlusGuard` / `TropicalMaxPlusGuard` | Idempotent `⊕`, Commutative `⊗` | `tropicalMinPlus` / `tropicalMaxPlus` | [`tropical.md`](tropical.md) |
| `Bottleneck` | `float64` | **Precondition:** weights $\ge 0$, non-`NaN` (no cycle hazard) | Idempotent `⊕`, Commutative `⊗` | `bottleneckCapacity` (`StarSemiring`) | [`bottleneck.md`](bottleneck.md) |
| `MaxProduct` | `float64` | **Guarded:** `MaxProductGuard` | Idempotent `⊕`, Commutative `⊗` | `maxProduct` (`StarSemiring`) | [`maxproduct.md`](maxproduct.md) |

### Counting, Marginalization & Linear Equilibrium

| Rig | Carrier (`T`) | Regime & Guard | Algebraic Laws | Lean 4 Proof | Card |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `SumProduct` | `float64` | **Guarded:** `SumProductGuard` | Non-idempotent `⊕`, Commutative `⊗` | `sumProduct` (`StarSemiring`) | [`sumproduct.md`](sumproduct.md) |
| `Log` | `float64` | **Guarded:** `LogGuard` | Non-idempotent `⊕`, Commutative `⊗` | *Isomorphic to `SumProduct` over $\mathbb{R}_{\ge 0}$* | [`log.md`](log.md) |
| `LinearField` | `float64` | **Guarded:** `LinearFieldGuard` | Subtractive, Commutative `⊗` | `exactRationalField` (`StarSemiring`) | [`field.md`](field.md) |

### Reachability & Symbolic Traces

| Rig | Carrier (`T`) | Regime & Guard | Algebraic Laws | Lean 4 Proof | Card |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Boolean` | `bool` | **Total:** unconditionally convergent | Idempotent `⊕`, Commutative `⊗` | `booleanConway` (`ConwayStarSemiring`) | [`boolean.md`](boolean.md) |
| `Regexp` | `string` | **Symbolic:** exclude `"∅"` literal | Idempotent `⊕`, Non-commutative `⊗` | *Kleene language algebra* | [`regexp.md`](regexp.md) |
| `Provenance` | `string` | **Symbolic:** syntactic expression builder (DAGs or idempotent provenance) | Non-idempotent / non-commutative *(syntactic)* | *Symbolic expression algebra* | [`provenance.md`](provenance.md) |
| `ShortLex` | `string` | **Precondition:** exclude `"∅"` literal | Idempotent `⊕`, Non-commutative `⊗` | `shortLex` / `shortLexConway` | [`shortlex.md`](shortlex.md) |

### Lattice & Number-Theoretic

| Rig | Carrier (`T`) | Regime & Guard | Algebraic Laws | Lean 4 Proof | Card |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Divisibility` / `DualDivisibility` | `uint64` | **Guarded (overflow):** `DivisibilityGuard` / `DualDivisibilityGuard` | Idempotent `⊕`, Commutative `⊗` | `divisibilityConway` / `dualDivisibilityConway` | [`divisibility.md`](divisibility.md) |

---

## Composable Combinators (4) & Specialized Dual Aliases (2)

| Combinator / Alias | Carrier (`T`) | Regime & Guard | Algebraic Laws | Lean 4 Proof | Card |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Product[A, B]` | `Tuple[A, B]` | **Inherits:** component guards | Inherits | `productSemiring` (`StarSemiring`) | [`product.md`](product.md) |
| `Lexicographic[A, B]` | `Tuple[A, B]` | **Guarded:** `LexicographicGuard` | Inherits (`A` selective & cancellative) | `lexicographicMinPlus` + counterexample | [`lexicographic.md`](lexicographic.md) |
| `Dual[T]` / `VectorDual4[T]` | `DualValue[T]` / `VectorDual4Value[T]` | **Guarded:** `Dual*Guard` / `VectorDual4*Guard` | Inherits | `dualStarSemiring` / `dualConway` | [`dual.md`](dual.md) |
| `Expectation` *(alias of `Dual(SumProduct)`)* | `ExpectationValue` | **Guarded:** `ExpectationGuard` | Non-idempotent `⊕`, Commutative `⊗` | `expectationSemiring` (`StarSemiring`) | [`expectation.md`](expectation.md) |
| `SecondOrderExpectation` *(alias of `Dual(Dual(SumProduct))`)* | `SecondOrderExpectationValue` | **Guarded:** `SecondOrderExpectationGuard` | Non-idempotent `⊕`, Commutative `⊗` | Nested `dualStarSemiring (dualStarSemiring exactRationalField)` (`T-13`) | [`second_order_expectation.md`](second_order_expectation.md) |
