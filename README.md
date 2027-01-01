# `star-schur`

Go library for **generalized Schur-complement and Kleene-star semiring state reduction**, with algebraic identities machine-checked in Lean 4 (`42` theorems, `0 sorry`) and Go implementations differentially tested against an exact Lean 4 oracle.

Given a weighted directed graph partitioned into **capturing (boundary) states** $X$ and **interior states** $Y$, `star-schur` eliminates $Y$ via exact 2×2 block Kleene-star / Schur-complement reduction to produce the equivalent $M \times M$ boundary operator on $X$:

$$S = A \oplus B \otimes D^{*} \otimes C$$

*(For `LinearField` equilibrium / Laplacian operators, `StateReducer` applies the Fundamental Form shift $M = I - W$ so $S = A - B D^{-1} C$.)*

- **Minimal runtime dependencies:** Go stdlib + `golang.org/x/sync` only.
- **13 base rigs + 4 composable combinators (`semiring/`):** `LinearField`, `TropicalMinPlus`, `TropicalMaxPlus`, `Bottleneck`, `SumProduct`, `MaxProduct`, `Log`, `Boolean`, `Divisibility`, `DualDivisibility`, `Regexp`, `Provenance`, `ShortLex`, composed via `Product`, `Lexicographic`, `Dual`, and `VectorDual4` (plus specialized `Expectation` / `SecondOrderExpectation` dual aliases) — each documented in [`docs/semiring-catalog/`](docs/semiring-catalog/README.md).
- **Lean 4 algebraic proofs + differential oracle (`formal/`):** 42 machine-checked theorems (`0 sorry`) over exact algebraic models (`ℚ`, `ℕ`, `Bool`, abstract `StarSemiring`/`ConwayStarSemiring`) certifying 2×2 Kleene-star unfolding, elimination-order invariance, vertex-separator scatter-gather, Meyer stochastic complement, Kron reduction, Gaussian precision-block Schur inverse, streaming delta equivalence, and dual-number sensitivity. Go `float64` implementations are differentially tested against an exact 17-rig Lean 4 executable oracle (`dgs-oracle`) via `pgregory.net/rapid` (IEEE-754 floating-point rounding itself is validated empirically via property tests, not proved in Lean 4).
- **Vertex-separator scatter-gather & streaming (`reducer/`, `streaming/`):** eliminate caller-partitioned subdomains independently in parallel using dense local working matrices (designed for small separators, e.g. $M \le 12$, where dense $O(M^2)$ beats sparse overhead), and re-fold only modified subdomains via `BoundaryCoordinator`.

## Install

```bash
go get github.com/stephen-mcelhose/star-schur@v0.3.1
```

## Quickstart

Eliminate interior node `2` to compute the shortest-path boundary operator between capturing nodes `1` and `3`:

```go
package main

import (
	"context"
	"fmt"

	"github.com/stephen-mcelhose/star-schur/graph"
	"github.com/stephen-mcelhose/star-schur/reducer"
	"github.com/stephen-mcelhose/star-schur/semiring"
)

func main() {
	solver := reducer.Solver[float64, semiring.TropicalMinPlus]{
		Rig:   semiring.TropicalMinPlus{},
		Guard: reducer.TropicalMinPlusGuard(), // fails fast on negative internal cycles
	}

	g := reducer.Graph[float64]{
		CapturingStates: graph.CapturingStates{1, 3}, // retained boundary; node 2 is eliminated
		Edges: []reducer.SemiringEdge[float64]{
			{SourceNode: 1, TargetNode: 2, Weight: 2.0},
			{SourceNode: 2, TargetNode: 3, Weight: 3.0},
			{SourceNode: 1, TargetNode: 3, Weight: 10.0},
		},
	}

	res, err := solver.Reduce(context.Background(), g)
	if err != nil {
		panic(err)
	}

	cost, ok := res.At(1, 3)
	fmt.Printf("min cost 1 -> 3 = %.1f (found=%v)\n", cost, ok)
	// Output: min cost 1 -> 3 = 5.0 (found=true)
}
```

> **Which API should I use?**
>
> | Entry Point | When to Use |
> |---|---|
> | `reducer.Solver[T, R]` | Any of the 13 base rigs + 4 combinators ([`semiring/README.md`](semiring/README.md)); pair cycle- or overflow-sensitive rigs with `reducer.*Guard()` ([`reducer/guards.go`](reducer/guards.go)). Set `g.Subdomains` for automatic parallel scatter-gather across isolated subdomains ([`T-05`](docs/math-toolbox.md)). |
> | `reducer.StateReducer` | Real-valued (`float64`) linear Schur complements (Laplacian / SPD equilibrium $A - B D^{-1} C$, Markov absorbing chains, DAGs) when you need automatic rejection of near-singular or poorly scaled 2×2 pivots ([scale-invariant Frobenius conditioning $\kappa_F$, `T-01`](docs/math-toolbox.md)). |
> | `streaming.SubdomainWorker` + `BoundaryCoordinator` | Live graphs where edge weights mutate incrementally and only affected subdomains should be re-reduced ($O(M^2)$ gather). |

## Documentation & Runnable Examples

- **Semiring reference cards (axioms, hazards, guards, DOIs):** [`docs/semiring-catalog/README.md`](docs/semiring-catalog/README.md) and [`semiring/README.md`](semiring/README.md)
- **Numerical tricks & conditioning ($\kappa_F$, $I-W$ shift, 2×2 Kleene star):** [`docs/math-toolbox.md`](docs/math-toolbox.md)
- **Mathematical foundation & falsifiable claims:** [`docs/paper.md`](docs/paper.md) and [`docs/falsifiable-claims.md`](docs/falsifiable-claims.md)
- **Lean 4 proofs & exact differential oracle:** [`formal/README.md`](formal/README.md)
- **Build a thin domain wrapper for your own graph:** [`docs/bring-your-own-graph.md`](docs/bring-your-own-graph.md)
- **CI-verified Go `Example*` tests** (also rendered on [pkg.go.dev](https://pkg.go.dev/github.com/stephen-mcelhose/star-schur)): [`graph/example_test.go`](graph/example_test.go), [`semiring/example_semirings_test.go`](semiring/example_semirings_test.go), [`reducer/example_test.go`](reducer/example_test.go), [`streaming/example_test.go`](streaming/example_test.go) *(includes concurrent-channel and distributed HTTP RPC worker → coordinator examples)*

## Packages

| Package | Responsibility |
|---|---|
| [`graph/`](graph/) | Core graph types (`NodeID`, `SubdomainID`, `CapturingStates`, `Edge`, `OperatorFamily`), weighted Laplacian builder (`BuildWeightedLaplacian`), and boundary/separator types |
| [`semiring/`](semiring/) | `Semiring[T]` interface, 2×2 block `Star2x2`, 13 base rigs & 4 combinators (`NewProduct`, `NewLexicographic`, `NewDual`, `NewVectorDual4`), and [`semiring/README.md`](semiring/README.md) |
| [`reducer/`](reducer/) | `StateReducer` (near-singular pivot rejection via [$\kappa_F$ conditioning](docs/math-toolbox.md), 2×2 + 1×1 Schur reduction), generic `Solver[T, R]`, vertex-separator parallel scatter-gather (`ReduceSemiringAcrossSubdomains`), `MergeSemiringReductions`, and `SemiringGuard[T]` hazard guards |
| [`streaming/`](streaming/) | Incremental `SubdomainWorker[T]` + deterministic sorted-gather `BoundaryCoordinator[T]` ($O(M^2)$ boundary delta updates) |
| [`formal/`](formal/README.md) | Lean 4 + Mathlib proofs (`formal/DGS/*.lean`) and 17-rig exact differential oracle (`formal/DGS/Oracle.lean`) |

## Verification

```bash
make check          # prose-check + formal-sync + catalog-check + gofmt + go vet + go test -race ./...
make verify-formal  # Lean 4 build + 17-rig Go <-> Lean rapid differential tests
```

## Domain Prose Read-Alouds

- **Linear & Fundamental-Form Schur Reduction ([`StateReducer.ReduceToCapturingStates`](reducer/reducer.go#L72), [`StateReducer.ReduceAcrossSubdomains`](reducer/reducer.go#L140)):** Validate capturing states, build the dense working matrix, shift absorbing/DAG families into Fundamental Form ($M = I - W$), eliminate interior states in 2×2 pairs (with 1×1 tail) guarded by scale-invariant Frobenius conditioning $\kappa_F$, and recover the boundary operator (plus parallel vertex-separator scatter-gather across subdomains).
- **Generic Star-Semiring Reduction & Composition ([`ReduceSemiringToCapturingStates`](reducer/semiring_scatter.go#L90), [`ReduceSemiringAcrossSubdomains`](reducer/semiring_scatter.go#L168), [`Solver.Reduce`](reducer/solver.go#L47), [`MergeSemiringReductions`](reducer/compose.go#L88)):** Verify vertex-separator isolation, scatter subdomain eliminations across goroutines using `Star2x2` + `SemiringGuard[T]`, gather boundary contributions via `semiring.Add`, and compose reduced boundary graphs hierarchically.
- **Incremental Streaming Boundary Maintenance ([`SubdomainWorker.Ingest`](streaming/worker.go#L109), [`BoundaryCoordinator.ApplyDelta`](streaming/coordinator.go#L81), [`BoundaryCoordinator.Snapshot`](streaming/coordinator.go#L103)):** Maintain per-subdomain edge state, re-reduce only the affected subdomain on mutation, emit a sequenced `SubdomainDelta[T]`, and gather live boundary contributions in deterministic sorted `SubdomainID` order.

## License

[MIT](LICENSE)
