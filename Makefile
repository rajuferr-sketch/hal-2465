# ECC-Forge task runner
# Everything you need day-to-day. Python 3 (with PyYAML) is required
# for catalog tooling and structural linting.

.DEFAULT_GOAL := help

.PHONY: help catalog catalog-check verify lint validate-yaml validate-json links stats install

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	        awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'

catalog: ## Regenerate CATALOG.md and catalog/registry.json
	python3 scripts/generate-catalog.py --json
	@echo "CATALOG.md refreshed. Commit it together with your content changes."

catalog-check: ## Verify CATALOG.md freshness (what CI enforces)
	python3 scripts/generate-catalog.py --check

verify: ## Full gate: Forge checks + upstream validators + JS test suite
	python3 scripts/generate-catalog.py --check
	python3 scripts/check_links.py
	python3 scripts/forge_lint.py
	@command -v node >/dev/null || { echo "node is required for upstream checks"; exit 1; }
	npm run catalog:check
	npm run command-registry:check
	node scripts/ci/check-unicode-safety.js
	node scripts/ci/validate-agents.js >/dev/null && echo "validators: agents OK"
	node scripts/ci/validate-commands.js >/dev/null && echo "validators: commands OK"
	node scripts/ci/validate-rules.js >/dev/null && echo "validators: rules OK"
	node scripts/ci/validate-skills.js >/dev/null && echo "validators: skills OK"
	node scripts/ci/validate-hooks.js >/dev/null && echo "validators: hooks OK"
	node tests/run-all.js 2>&1 | tail -2

lint: validate-yaml validate-json links ## Run all structural linting

validate-yaml: ## Parse every YAML file (fails on malformed frontmatter)
	python3 scripts/forge_lint.py --yaml

validate-json: ## Parse every JSON file
	python3 scripts/forge_lint.py --json

links: ## Verify markdown links in Forge docs resolve
	python3 scripts/check_links.py

stats: ## Print content inventory counts
	@echo "skills:    $$(ls -d skills/*/ | wc -l)"
	@echo "commands:  $$(ls commands/*.md | wc -l)"
	@echo "rules:     $$(ls -d rules/*/ | wc -l) stacks"
	@echo "agents:    $$(ls agents/*.md | wc -l)"
	@echo "workflows: $$(ls .github/workflows/*.yml | wc -l)"

install: ## Run the interactive installer
	./install.sh
