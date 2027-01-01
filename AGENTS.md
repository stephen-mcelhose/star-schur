# Repository Process & Agent Guide

## Core Goal
Maintain **`star-schur`** as a minimal, MIT-licensed, formally verified Go + Lean 4 library for **generalized Schur-complement and Kleene-star semiring state reduction** (`graph/`, `semiring/`, `reducer/`, `streaming/`, `formal/`).

## Pure-Math Scope Discipline
- Keep runtime dependencies strictly minimal: **Go stdlib + `golang.org/x/sync` only** (zero SQL, zero telemetry/OTLP, zero domain wrappers).
- Domain wrappers, telemetry ingestion, detectors, and interactive apps live downstream (e.g., `github.com/stephen-mcelhose/distributed-graph-solvers`).

## Math-Looks-Like-Math Principle
- **Validate inputs once at the public boundary:** reject invalid enums, empty slices, nil handles, and non-finite (`NaN`/`Inf`) inputs on entry — never repeat defensive input guards inside inner math loops.
- **Express numerical invariants as mathematical inequalities:** use IEEE-754 comparison rules so single inequalities like `!(kappaF <= max)` and `!(relativePivot >= ratio)` replace `math.IsNaN`/`math.IsInf` ladders.
- **Keep inner math leaves pure algebra:** zero I/O and zero formatting clutter inside elimination and transform kernels.

## Intellectual Property & Citation Hygiene (MIT License)
1. **Clean-room math & algorithms only:** Implement mathematical definitions, axioms, and algorithms from first principles (`17 U.S.C. § 102(b)`). Never copy prose, figures, tables, or code from textbooks or papers.
2. **Canonical primary-source URLs:** Prefer `https://doi.org/...` or official open-access venues (`arxiv.org`, `aclanthology.org`, `cran.r-project.org`). Never link personal or author-hosted PDF mirrors.
3. **No bundled third-party datasets:** Use tiny synthetic examples or uncopyrightable public historical facts only.
4. **MIT-compatible runtime dependencies:** Every runtime dependency must be MIT/BSD/Apache-2.0 compatible (`pgregory.net/rapid` MPL-2.0 is strictly test-only).
5. **Verify before merging:** Run `make check` and (for algebraic/formal changes) `make verify-formal`.

## Quality Gates
- Run `make check` (`prose-check`, `formal-sync`, `catalog-check`, `gofmt -l -s`, `go vet ./...`, `go test -race ./...`) before every commit.
- Never commit directly on `main` — use an isolated branch/worktree and merge via PR.
