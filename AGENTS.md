# Repository Process & Agent Guide

## Core Goal
Maintain **`star-schur`** as a minimal, MIT-licensed, formally verified Go + Lean 4 library for **generalized Schur-complement and Kleene-star semiring state reduction** (`graph/`, `semiring/`, `reducer/`, `streaming/`, `formal/`).

## Repo Layout
- `graph/` — core graph types (`NodeID`, `SubdomainID`, `CapturingStates`, `Edge`, `OperatorFamily`), weighted Laplacian builder (`BuildWeightedLaplacian`), and separator types.
- `semiring/` — `Semiring[T]` / `SubtractiveSemiring[T]` interfaces, 2×2 block `Star2x2`, 13 base rigs & 4 composable combinators (`NewProduct`, `NewLexicographic`, `NewDual`, `NewVectorDual4`, plus `Expectation` / `SecondOrderExpectation` dual aliases), and `semiring/README.md`.
- `reducer/` — `StateReducer` (scale-invariant Frobenius conditioning $\kappa_F$, 2×2 + 1×1 Schur reduction), generic `Solver[T, R]`, vertex-separator parallel scatter-gather (`ReduceSemiringAcrossSubdomains`), `MergeSemiringReductions`, and `SemiringGuard[T]` hazard guards.
- `streaming/` — incremental `SubdomainWorker[T]` + deterministic sorted-gather `BoundaryCoordinator[T]` ($O(M^2)$ boundary delta updates).
- `formal/` — Lean 4 + Mathlib compile-time algebraic proofs (`formal/DGS/*.lean`, 42 theorems, 0 `sorry`) and 17-rig exact differential oracle (`formal/DGS/Oracle.lean`).
- `docs/` — core mathematical foundation (`paper.md`, `math-toolbox.md`, `falsifiable-claims.md`, `adversarial-review.md`, `bring-your-own-graph.md`) and 16 RFD cards (`docs/semiring-catalog/`).
- `.agents/skills/` — repo-local skills (`formal-verification`, `pr-review`, `runnable-spec`, `doc-review`, `bring-your-own-graph`).

## Pure-Math Scope Discipline
- Keep runtime dependencies strictly minimal: **Go stdlib + `golang.org/x/sync` only**.
- Domain wrappers, telemetry ingestion, detectors, and interactive apps live in downstream repositories (e.g., `github.com/stephen-mcelhose/distributed-graph-solvers`).

## Audience Calibration (Documentation & Prose)
- **Primary audience:** Software and platform engineers new to algebraic graph state reduction. Lead with concrete operational rules, explicit preconditions, and plain cause-and-effect; place formal math terms in parentheses or the glossary. Never name skill-level models inside user-facing docs.
- **Secondary audience:** Applied mathematicians and researchers auditing rigor — served by exact identities, canonical primary-source DOIs, `docs/math-toolbox.md`, `docs/semiring-catalog/`, and `formal/`.

## Development Protocol (Type-First + Bottom-Up TDD)
1. **Type-First & Stub-First:** Define domain types and interfaces before implementing logic; verify `go build ./...` passes before writing leaf logic.
2. **Domain Prose Read-Aloud Gate (Mandatory):**
   - Read every public orchestrator aloud top-to-bottom down to its leaf calls as connected domain prose before writing leaf implementations or tests.
   - Keep **Domain Prose Read-Alouds** in `README.md` and `formal/README.md` up to date (`make prose-check`).
3. **Red → Green → Refactor:** Write failing unit and `pgregory.net/rapid` invariant tests (using inner `rt`, never outer `t`), implement minimal clean code, then run `make check`.
4. **Formal Verification Gate:** Any change to algebraic laws, semiring combinators, guards, or `formal/DGS/*.lean` requires `make verify-formal` (see `.agents/skills/formal-verification/SKILL.md`).
5. **Dual-Persona PR Review:** Run independent review per `.agents/skills/pr-review/SKILL.md` before merging math/solver PRs.

## Math-Looks-Like-Math Principle (Boundary Discipline)
- **Validate inputs once at the public boundary:** reject invalid enums, empty slices, nil handles, and non-finite (`NaN`/`Inf`) inputs on entry — never repeat defensive input guards inside inner math loops.
- **Express numerical invariants as mathematical inequalities:** use IEEE-754 comparison rules so single inequalities like `!(kappaF <= max)` and `!(relativePivot >= ratio)` replace `math.IsNaN`/`math.IsInf` ladders.
- **Keep inner math leaves pure algebra:** zero I/O and zero formatting clutter inside elimination and transform kernels.

## Intellectual Property & Citation Hygiene (MIT License)
1. **Clean-room math & algorithms only:** Implement mathematical definitions, axioms, and algorithms from first principles (`17 U.S.C. § 102(b)`). Never copy prose, figures, tables, or code from textbooks or papers.
2. **Canonical primary-source URLs:** Prefer `https://doi.org/...` or official open-access venues (`arxiv.org`, `aclanthology.org`, `cran.r-project.org`). Never link personal or author-hosted PDF mirrors.
3. **No bundled third-party datasets:** Use tiny synthetic examples or uncopyrightable public historical facts only.
4. **MIT-compatible runtime dependencies:** Every runtime dependency must be MIT/BSD/Apache-2.0 compatible (`pgregory.net/rapid` MPL-2.0 is strictly test-only).
5. **Verify before merging:** Run `make check` and (for algebraic/formal changes) `make verify-formal`.

## Quality Gates & Git Hygiene
- Run `make check` (`prose-check`, `formal-sync`, `catalog-check`, `gofmt -l -s`, `go vet ./...`, `go test -race ./...`) before every commit.
- Never commit directly on `main` — create an isolated branch/worktree and merge via PR.
