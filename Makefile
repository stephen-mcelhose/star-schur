.DEFAULT_GOAL := help
SHELL := /bin/bash

SPEC_DIR ?=

SPEC_OUT_FLAG := $(if $(SPEC_DIR),--out-dir $(SPEC_DIR),)

.PHONY: help check go-fmt go-fmt-check go-fix go-vet go-lint go-test go-doc go-check go-bench \
	specs specs-graph specs-semiring specs-reducer specs-streaming \
	prose-check formal-sync catalog-check catalog-links lean-install verify-formal release

help: ## Show available targets
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

go-fmt: ## Format Go files with gofmt -s
	gofmt -w -s .

go-fmt-check: ## Check Go formatting without modifying files
	@unformatted=$$(gofmt -l -s .); \
	if [ -n "$$unformatted" ]; then \
		echo "Unformatted Go files:"; echo "$$unformatted"; exit 1; \
	fi

go-fix: ## Apply Go language/stdlib modernizations via go fix
	go fix ./...

go-vet: ## Run go vet across all Go packages
	go vet ./...

go-lint: ## Run golangci-lint (complexity + gosec/revive/unparam/misspell)
	golangci-lint run ./...

go-test: ## Run Go unit, property, and Example tests with race detector
	go test -race ./...

go-doc: ## Render Go package documentation for all public packages
	go doc ./graph && go doc ./semiring && go doc ./reducer && go doc ./streaming

go-check: go-fmt-check go-vet go-test ## Run Go format check, vet, and race-checked tests

go-bench: ## Run Go semiring scatter-gather and streaming benchmarks
	go test -run='^$$' -bench='Benchmark(ReduceSemiring|Hierarchical1000Node)' -benchmem ./reducer
	go test -run='^$$' -bench='BenchmarkStreamingUpdate_vs_BatchReduce' -benchmem ./streaming

specs: ## Print all RFC 2119 runnable specs to stdout (pass SPEC_DIR=dir to write files)
	python3 scripts/generate_specs.py --all $(SPEC_OUT_FLAG)

specs-graph: ## Print RFC 2119 runnable specs for ./graph to stdout
	python3 scripts/generate_specs.py --pkg ./graph $(SPEC_OUT_FLAG)

specs-semiring: ## Print RFC 2119 runnable specs for ./semiring to stdout
	python3 scripts/generate_specs.py --pkg ./semiring $(SPEC_OUT_FLAG)

specs-reducer: ## Print RFC 2119 runnable specs for ./reducer to stdout
	python3 scripts/generate_specs.py --pkg ./reducer $(SPEC_OUT_FLAG)

specs-streaming: ## Print RFC 2119 runnable specs for ./streaming to stdout
	python3 scripts/generate_specs.py --pkg ./streaming $(SPEC_OUT_FLAG)

prose-check: ## Verify clickable Domain Prose Read-Aloud file#L<line> anchors
	python3 scripts/check_read_alouds.py

formal-sync: ## Verify Lean 4 soundness escapes, DGS.lean imports, and math-toolbox coverage
	python3 scripts/check_formal_sync.py

catalog-check: ## Verify 1:1 semiring catalog cards, paths, and guards
	python3 scripts/check_semiring_catalog.py

catalog-links: ## Verify all external DOIs and reference URLs in docs/semiring-catalog/ (live network)
	python3 scripts/check_semiring_catalog.py --check-links

lean-install: ## Install elan (Lean 4), pinned formal/lean-toolchain, and prebuilt Mathlib cache
	@if ! command -v elan >/dev/null 2>&1 && [ ! -x "$$HOME/.elan/bin/elan" ]; then \
	  echo "Installing elan (Lean 4 version manager)..."; \
	  curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y --default-toolchain none; \
	fi
	@ELAN_BIN="$$(command -v elan 2>/dev/null || echo "$$HOME/.elan/bin/elan")"; \
	LAKE_BIN="$$(command -v lake 2>/dev/null || echo "$$HOME/.elan/bin/lake")"; \
	TOOLCHAIN="$$(cat formal/lean-toolchain | tr -d '[:space:]')"; \
	"$$ELAN_BIN" toolchain install "$$TOOLCHAIN"; \
	"$$LAKE_BIN" -d formal update; \
	(cd formal && "$$LAKE_BIN" exe cache get)

verify-formal: formal-sync ## Build Lean 4 proofs & dgs-oracle and run Go rapid differential tests
	@LAKE_BIN="$$(command -v lake 2>/dev/null || ([ -x "$$HOME/.elan/bin/lake" ] && echo "$$HOME/.elan/bin/lake"))"; \
	test -n "$$LAKE_BIN" || { echo "Missing 'lake' (Lean 4); run 'make lean-install' first."; exit 1; }; \
	"$$LAKE_BIN" -d formal build
	DGS_REQUIRE_LEAN_ORACLE=1 go test -v -race -run TestLeanOracle ./reducer

check: prose-check formal-sync catalog-check go-check ## Run prose, formal-sync, catalog-check, and Go race-checked tests

# SemVer rules (https://semver.org/):
#   - Pre-1.0 (v0.Y.Z): bump MINOR for new features or breaking API changes, PATCH for fixes/docs.
#   - Post-1.0 (vX.Y.Z): bump MAJOR for breaking API changes, MINOR for backwards-compatible features, PATCH for fixes.
release: ## Tag & publish a GitHub release (usage: make release VERSION=vX.Y.Z [DRY_RUN=1])
	@set -euo pipefail; \
	if [ -z "$${VERSION:-}" ] || ! echo "$$VERSION" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$$'; then \
		latest="$$(git describe --tags --abbrev=0 2>/dev/null || echo 'v0.0.0')"; \
		echo "Usage: make release VERSION=vX.Y.Z [DRY_RUN=1]" >&2; \
		echo "Current latest tag: $$latest (SemVer rules: https://semver.org/)" >&2; \
		echo "  Pre-1.0:  bump minor for features/breaking changes, patch for fixes/docs" >&2; \
		echo "  Post-1.0: bump major for breaking, minor for features, patch for fixes" >&2; \
		exit 1; \
	fi; \
	command -v gh >/dev/null 2>&1 || { echo "Missing 'gh' CLI" >&2; exit 1; }; \
	branch="$$(git rev-parse --abbrev-ref HEAD)"; \
	test "$$branch" = "main" || { echo "Refusing to release from branch '$$branch' (must be on 'main')" >&2; exit 1; }; \
	test -z "$$(git status --porcelain)" || { echo "Working tree is dirty; commit or stash changes first" >&2; exit 1; }; \
	git fetch origin main --tags --quiet; \
	test "$$(git rev-parse HEAD)" = "$$(git rev-parse origin/main)" || { echo "Local 'main' is not synced with 'origin/main'" >&2; exit 1; }; \
	! git rev-parse -q --verify "refs/tags/$$VERSION" >/dev/null || { echo "Tag '$$VERSION' already exists" >&2; exit 1; }; \
	grep -q "star-schur@$$VERSION" README.md || { echo "README.md install snippet does not reference star-schur@$$VERSION" >&2; exit 1; }; \
	$(MAKE) check; \
	$(MAKE) go-lint; \
	if [ "$${DRY_RUN:-0}" = "1" ]; then \
		echo "[DRY_RUN] Ready to run: gh release create $$VERSION --target main --generate-notes --title $$VERSION"; \
	else \
		gh release create "$$VERSION" --target main --generate-notes --title "$$VERSION"; \
	fi
