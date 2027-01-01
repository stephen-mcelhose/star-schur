# `semiring` — Star-Semiring Catalog & Algebraic Metadata

Single source of truth for the algebraic properties, value domains, convergence hazards, and operational routing of `star-schur`'s **13 base rigs + 4 composable combinators** (plus 2 specialized dual aliases) implementing [`Semiring[T]`](semiring.go). For per-rig RFD cards (contract tables, numerical hazards, verified DOIs, and Lean 4 proofs), see **[`docs/semiring-catalog/`](../docs/semiring-catalog/README.md)**. Building a custom domain wrapper? Start with **[Bring Your Own Graph: Thin Wrapper Generator](../docs/bring-your-own-graph.md)**.

Rigs are grouped by **computational intent** (Base Families → Combinators), with **guard regime** (`Total`, `Precondition`, `Guarded`, `Symbolic`) and **algebraic laws** (`Idempotent ⊕`, `Commutative ⊗`, `Additive Inverses`) inline.

---

## 1. Base Rigs (13)

### 1.1 Optimization

| Semiring | Go Type `T` | Math Domain | `Plus (⊕)` | `Times (⊗)` | `Zero` | `One` | `Star (a*)` | Idempotent `⊕` | Commutative `⊗` | Additive Inverses | Guard Regime & Hazard | Primary Domain |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | :---: | --- | --- |
| [`TropicalMinPlus`](tropical.go) | `float64` | $\mathbb{R} \cup \{+\infty\}$ | $\min(a,b)$ | $a + b$ | $+\infty$ | `0.0` | `0.0` if $a \ge 0$, else $-\infty$ | Yes | Yes | No | **Guarded:** negative cycles ($a < 0$) → `reducer.TropicalMinPlusGuard()` | Shortest path |
| [`TropicalMaxPlus`](tropical.go) | `float64` | $\mathbb{R} \cup \{-\infty\}$ | $\max(a,b)$ | $a + b$ | $-\infty$ | `0.0` | `0.0` if $a \le 0$, else $+\infty$ | Yes | Yes | No | **Guarded:** positive cycles ($a > 0$) → `reducer.TropicalMaxPlusGuard()` | Critical path / scheduling |
| [`Bottleneck`](bottleneck.go) | `float64` | $\mathbb{R}_{\ge 0} \cup \{+\infty\}$ | $\max(a,b)$ | $\min(a,b)$ | `0.0` | $+\infty$ | $+\infty$ | Yes | Yes | No | **Precondition:** requires finite/non-`NaN` weights $\ge 0$ (no cycle hazard) | Widest-path capacity |
| [`MaxProduct`](maxproduct.go) | `float64` | $[0, 1]$ | $\max(a,b)$ | $a \times b$ | `0.0` | `1.0` | `1.0` if $a \le 1$, else $+\infty$ | Yes | Yes | No | **Guarded:** weights $\notin [0,1]$ or 2-cycle $> 1$ → `reducer.MaxProductGuard()` | Viterbi MAP decoding |

### 1.2 Counting, Marginalization & Linear Equilibrium

| Semiring | Go Type `T` | Math Domain | `Plus (⊕)` | `Times (⊗)` | `Zero` | `One` | `Star (a*)` | Idempotent `⊕` | Commutative `⊗` | Additive Inverses | Guard Regime & Hazard | Primary Domain |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | :---: | --- | --- |
| [`SumProduct`](sumproduct.go) | `float64` | $\mathbb{R}_{\ge 0}$ ($\rho(D) < 1$) | $a + b$ | $a \times b$ | `0.0` | `1.0` | $\frac{1}{1-a}$ ($+\infty$ if $a \ge 1$) | No | Yes | No | **Guarded:** spectral radius $\rho(D) \ge 1$ → `reducer.SumProductGuard()` | Graphical-model marginals |
| [`Log`](log.go) | `float64` | $\mathbb{R}_{\le 0} \cup \{-\infty\}$ | $\operatorname{logaddexp}(a,b)$ | $a + b$ | $-\infty$ | `0.0` | $-\ln(-\operatorname{expm1}(a))$ ($+\infty$ if $a \ge 0$) | No | Yes | No | **Guarded:** non-negative log-loop ($a \ge 0$) → `reducer.LogGuard()` | Log-space forward marginals |
| [`LinearField`](field.go) | `float64` | $\mathbb{R}$ | $a + b$ | $a \times b$ | `0.0` | `1.0` | $\frac{1}{1-a}$ ($+\infty$ near $1$) | No | Yes | Yes | **Guarded:** singularity / ill-conditioning → `reducer.LinearFieldGuard()` or `StateReducer` ($\kappa_F$) | Electrical Kron / Laplacian |

### 1.3 Reachability & Symbolic Traces

| Semiring | Go Type `T` | Math Domain | `Plus (⊕)` | `Times (⊗)` | `Zero` | `One` | `Star (a*)` | Idempotent `⊕` | Commutative `⊗` | Additive Inverses | Guard Regime & Hazard | Primary Domain |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | :---: | --- | --- |
| [`Boolean`](boolean.go) | `bool` | $\{\text{false}, \text{true}\}$ | $a \lor b$ | $a \land b$ | `false` | `true` | `true` | Yes | Yes | No | **Total:** unconditionally convergent | Reachability / isolation |
| [`Regexp`](regexp.go) | `string` | Formal languages over $\Sigma^*$ *(modulo language equivalence, `C-15`)* | `(a\|b)` | `ab` | `"∅"` | `""` ($\varepsilon$) | `(a)*` (`""` for `"∅"` / `""`) | Yes | **No** | No | **Symbolic:** do not use `"∅"` as a literal label | Path regex synthesis |
| [`Provenance`](provenance.go) | `string` | Syntactic expression builder for symbolic polynomials *(acyclic $\mathbb{N}[X]$; `Star("1")="1"` sound only under idempotent/absorptive provenance, `C-15`)* | `(a + b)` | `(a · b)` | `"0"` | `"1"` | `(a)*` (`"1"` for `"0"` / `"1"`) | No *(syntactic)* | No *(syntactic)* | No | **Symbolic:** cyclic non-idempotent $\mathbb{N}[X]$ breaks $1^* = 1 \oplus 1 \otimes 1^*$ (use DAGs or idempotent `PosBool[X]`, `C-15`) | Relational query lineage |
| [`ShortLex`](shortlex.go) | `string` | Free monoid $\Sigma^*$ under [shortlex order](https://en.wikipedia.org/wiki/Shortlex_order) *(length first, then lex)* | $\min_{\text{sl}}(a,b)$ | `a + b` | `"∅"` | `""` ($\varepsilon$) | `""` *(always)* | Yes | **No** | No | **Precondition:** unconditionally convergent; exclude `"∅"` (use fixed-width `EncodeShortLexToken`) | Single-witness path extraction |

### 1.4 Lattice & Number-Theoretic

| Semiring | Go Type `T` | Math Domain | `Plus (⊕)` | `Times (⊗)` | `Zero` | `One` | `Star (a*)` | Idempotent `⊕` | Commutative `⊗` | Additive Inverses | Guard Regime & Hazard | Primary Domain |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | :---: | --- | --- |
| [`Divisibility`](divisibility.go) | `uint64` | $\mathbb{N}_0 = \{0, 1, 2, \dots\}$ | $\gcd(a, b)$ | $\operatorname{lcm}(a, b)$ | `0` | `1` | `1` | Yes | Yes | No | **Guarded (overflow):** `uint64` `lcm` overflow → `WillLCMOverflow` / `reducer.DivisibilityGuard()` | Multi-rate SDF clock sync & divisibility bounds |
| [`DualDivisibility`](divisibility.go) | `uint64` | $\mathbb{N}_0$ (`0` is top $\infty$) | $\operatorname{lcm}(a, b)$ | $\gcd(a, b)$ | `1` | `0` | `0` | Yes | Yes | No | **Guarded (overflow):** `uint64` `lcm` overflow → `WillLCMOverflow` / `reducer.DualDivisibilityGuard()` | Simultaneous barrier-join hyperperiods & dual bounds |

---

## 2. Composable Combinators (4) & Specialized Dual Aliases (2)

| Combinator / Alias | Go Type `T` | Math Domain | `Plus (⊕)` | `Times (⊗)` | `Zero` | `One` | `Star (a*)` | Idempotent `⊕` | Commutative `⊗` | Additive Inverses | Guard Regime & Hazard | Primary Domain |
| --- | --- | --- | --- | --- | --- | --- | --- | :---: | :---: | :---: | --- | --- |
| [`Product[A, B]`](product.go) | `Tuple[A, B]` | $A \times B$ | Component-wise | Component-wise | `(0_A, 0_B)` | `(1_A, 1_B)` | `(a^*, b^*)` | Inherits | Inherits | Inherits | **Inherits:** combine component guards | Independent multi-attribute tracing |
| [`Lexicographic[A, B]`](lexicographic.go) | `Tuple[A, B]` | $A \times B$ (`A comparable`) | Atomic winner on `A`, tie-break via `B` | Component-wise (`Zero_A` annihilates) | `(0_A, 0_B)` | `(1_A, 1_B)` | Tie-breaks `A.One()` loops via `B.Star` | Inherits | Inherits | No | **Guarded:** `A` **must** be selective & cancellative (`TropicalMinPlus` / `TropicalMaxPlus`, **not** `Bottleneck`) | Coupled cost + hop tie-breaking |
| [`Dual[T]`](dual.go) | `DualValue[T]` (`Primary`, `Derivative`) | $K[\varepsilon]/(\varepsilon^2)$ (`T comparable`) | $(k_1 \oplus k_2, d_1 \oplus d_2)$ | $(k_1 \otimes k_2, k_1 d_2 \oplus d_1 k_2)$ | `(0_K, 0_K)` | `(1_K, 0_K)` | $(k^*, k^* d k^*)$ | Inherits | Inherits | Inherits | **Guarded:** `DualSumProductGuard`, `DualLinearFieldGuard`, `DualLogGuard`, `DualTropicalMinPlusGuard` | Forward-mode autodiff, exact Kron $\partial L_{\text{red}}/\partial g_e$, waypoint/1-upgrade paths |
| [`VectorDual4[T]`](dual.go) | `VectorDual4Value[T]` (`Primary`, `Derivatives [4]T`) | $K[\varepsilon_0..\varepsilon_3]/(\varepsilon_i\varepsilon_j=0)$ | Component-wise | Leibniz per channel | `(0_K, [0_K..])` | `(1_K, [0_K..])` | Shared `k*`, $k^* d_i k^*$ per channel | Inherits | Inherits | Inherits | **Guarded:** `reducer.VectorDual4SumProductGuard()` / `VectorDual4Guard(...)` | 4 simultaneous coupled measurements sharing 1 `Star` pass |
| [`Expectation`](expectation.go) *(alias of `Dual(SumProduct)`)* | `ExpectationValue` (`Probability`, `WeightedValue`) | $\mathbb{R}_{\ge 0} \times \mathbb{R}$ ($\rho(D_P) < 1$) | $(p_1+p_2, v_1+v_2)$ | $(p_1p_2, p_1v_2+p_2v_1)$ | `(0, 0)` | `(1, 0)` | $(\frac{1}{1-p}, \frac{v}{(1-p)^2})$ | No | Yes | No *(on `Probability`)*; Yes *(on `WeightedValue`)* | **Guarded:** $\rho(D_P) \ge 1$ or non-finite `WeightedValue` → `reducer.ExpectationGuard()` | Single-pass probability + expected latency/cost/dwell time |
| [`SecondOrderExpectation`](second_order_expectation.go) *(alias of `Dual(Dual(SumProduct))`)* | `SecondOrderExpectationValue` | $\mathbb{R}_{\ge 0} \times \mathbb{R}^3$ | Component-wise | Nested Leibniz | `(0, 0, 0, 0)` | `(1, 0, 0, 0)` | Nested `Dual.Star` | No | Yes | No *(on `Probability`)*; Yes *(on moments)* | **Guarded:** $\rho(D_P) \ge 1$ or non-finite moments → `reducer.SecondOrderExpectationGuard()`; cubic $u^3$ conditioning near $\rho \to 1$ | Single-pass mean, variance, covariance, and varentropy across cyclic retry loops |

### 2.1 Choosing a Multi-Measurement Combinator (`Product` vs. `Lexicographic` vs. `Dual`)

| What you want on one graph in 1 pass | Combinator / Rig |
| :--- | :--- |
| **2+ independent objectives** (e.g., shortest latency + reachability + bottleneck) | [`Product[A, B]`](product.go) |
| **Winning-path carry-along / tie-breaking** (min latency + hops *on that winning path*) | [`Lexicographic[A, B]`](lexicographic.go) |
| **Base rig + 1 coupled derivative, expectation, or waypoint** (any `Semiring[T]`) | [`Dual[T]`](dual.go) |
| **Base rig + 4 coupled measurements sharing 1 `Star`** (e.g., prob + latency + hops + cost + surprisal) | [`VectorDual4[T]`](dual.go) |
| **Exact variance, covariance, or varentropy** across cyclic graphs | [`SecondOrderExpectation`](second_order_expectation.go) |

> **Constructor safety:** Construct combinator rigs with `NewProduct` / `MustNewProduct`, `NewLexicographic` / `MustNewLexicographic`, `NewDual` / `MustNewDual`, or `NewVectorDual4` / `MustNewVectorDual4` (all `New*` constructors validate non-nil base rigs — including nested combinators — and return `ErrNilBaseSemiring` on nil; e.g., `semiring.NewLexicographic(semiring.TropicalMinPlus{}, semiring.ShortLex{})` or `semiring.MustNewDual(semiring.SumProduct{})`) instead of raw struct literals.

---

## 3. Choosing a Rig & Guard

- **Shortest / Longest / Critical Path:** `TropicalMinPlus` (`TropicalMinPlusGuard`) or `TropicalMaxPlus` (`TropicalMaxPlusGuard`).
- **Bottleneck / Widest Path:** `Bottleneck` (no cycle hazard; requires non-negative, non-`NaN` capacities).
- **Exact Linear / Laplacian Schur Complement:** `LinearField` (`LinearFieldGuard`, or `reducer.StateReducer` with scale-invariant $\kappa_F$ conditioning).
- **Convergent Path Sums & Marginals:** `SumProduct` (`SumProductGuard`, $\rho(D) < 1$), or `Log` (`LogGuard`) to avoid deep-path float64 underflow.
- **Most Probable Path (MAP):** `MaxProduct` (`MaxProductGuard`), or `TropicalMaxPlus` / `TropicalMinPlus` in log-probability space.
- **Reachability & Symbolic Paths:** `Boolean` (always convergent), `Regexp` (path expressions), `Provenance` (syntactic expression builder for symbolic lineage), `ShortLex` (exact minimum-hop path token sequence).
- **Coupled Multi-Metric & Sensitivity:** `Expectation` (`ExpectationGuard`), `SecondOrderExpectation` (`SecondOrderExpectationGuard`), `Dual` / `VectorDual4` (`Dual*Guard` / `VectorDual4*Guard`), `Lexicographic` (`LexicographicGuard` / `LexicographicMinPlusGuard` for atomic tie-breaking; never use `Product` for coupled tie-breaking).

Every rig has a full RFD specification card in [`docs/semiring-catalog/`](../docs/semiring-catalog/README.md) with axioms, known numerical hazards, Lean 4 proof references, and verified primary-source DOIs.
