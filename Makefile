.DEFAULT_GOAL := help
SHELL := /bin/bash

.PHONY: help check go-fmt go-fmt-check go-fix go-vet go-test go-check go-bench \
	prose-check formal-sync catalog-check catalog-links lean-install verify-formal

help: ## Show available targets
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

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

go-test: ## Run Go unit, property, and Example tests with race detector
	go test -race ./...

go-check: go-fmt-check go-vet go-test ## Run Go format check, vet, and race-checked tests

go-bench: ## Run Go semiring scatter-gather and streaming benchmarks
	go test -run='^$$' -bench='Benchmark(ReduceSemiring|Hierarchical1000Node)' -benchmem ./reducer
	go test -run='^$$' -bench='BenchmarkStreamingUpdate_vs_BatchReduce' -benchmem ./streaming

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
