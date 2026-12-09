# ECC-Forge Verification Record

This document records that the Forge edition passes the **complete upstream CI suite locally**, in addition to its own Forge gates. It is the integrity receipt of the fork: same content, same history, no regressions, upstream quality bar fully maintained.

Verified against upstream `affaan-m/ECC` at commit `4adeee67` (ECC 2.2.3), Forge edition `1.0.1`. The fork history is the full upstream history (5175 commits) plus a single Forge commit — see [UPSTREAM-FORK.md](UPSTREAM-FORK.md).

## Environment

- Node.js 24 (upstream requires `>=18`), npm dependencies installed with `--ignore-scripts`
- Python 3 with `pyyaml`; provider SDKs for the Python suite: `openai==2.34.0`, `anthropic>=0.130`, `httpx`, `httpx2>=2.16.0` (the anthropic pin matters: `0.120.x` rejects `httpx2.Client` instances)
- No `ssh-keygen` in the sandbox: 3 release-signing assertions cannot run here; they fail identically on the pristine upstream clone in this environment and pass on GitHub runners (ubuntu images ship ssh-keygen). Reference run on the pristine upstream clone: same 3 failures.

## Results

| Check | Command | Result |
|---|---|---|
| Upstream content validators (14 scripts) | `npm run test:validators` | PASS |
| Upstream catalog count check | `npm run catalog:check` | PASS (72 agents / 328 skills / 99 commands) |
| Upstream command registry check | `npm run command-registry:check` | PASS |
| Upstream JS test suite | `node tests/run-all.js` | **9542 passed, 3 environment failures** (ssh-keygen missing — see Environment; 0 fork-caused failures) |
| Upstream Python suite | `python -m pytest tests/test_*.py skills/ecc-contribution-review/tests/ -m "not integration"` | **752 passed, 4 skipped, 0 failed** |
| Upstream minimum-OpenAI-SDK job | `pytest tests/test_provider_tools.py tests/test_atlas_provider.py tests/test_astraflow_provider.py tests/test_resolver.py` with `openai==2.34.0` | **122 passed, 0 failed** |
| Upstream unittest suite | `python3 -m unittest discover -s skills/ecc-contribution-review/tests` | 55 passed |
| Upstream markdownlint | `npx markdownlint '**/*.md' --ignore node_modules` | PASS |
| Upstream eslint | `npx eslint .` | 0 errors (219 pre-existing warnings, same class as upstream) |
| Forge catalog freshness | `make catalog-check` | PASS |
| Forge link integrity | `make links` | PASS |
| Forge YAML/JSON lint | `make lint` | PASS |
| Forge markdownlint on Forge docs | `npx markdownlint-cli README.md README.it-IT.md CATALOG.md CHANGELOG.md docs/UPSTREAM-FORK.md docs/FORGE-OVERVIEW.md` | PASS |

## One command to re-verify

```bash
make verify     # Forge gates + upstream validators + the full JS suite (runs ~20 minutes)
```

For the full Python suite as well, follow the environment section above, then run the two pytest commands from the table.

## Notes

- `node_modules` and installed SDKs are environment-only; they are git-ignored and not part of the repository.
- Running the suites locally generates a few build artifacts (for example `.opencode/agents/`); `git clean -fd` removes them and is required before committing after a full verification run.
- The 4 skipped Python tests are skipped by upstream design (marker-based skips), not by the fork.
- The 219 eslint warnings are pre-existing upstream findings; upstream CI fails on errors only, and there are none.
- Because the fork carries the upstream git history, history-asserting upstream tests (Grok source pin, registry evidence) pass unchanged.

## Shipped archive re-verification (2026-12-09, Forge 1.0.1)

Independent re-verification of the corrected release package, in an independent environment (Node.js 24.23, Python 3.12, git 2.47):

| Check | Result |
|---|---|
| Forge `catalog-check` / link integrity / structural lint | PASS |
| Upstream content validators (all scripts) | PASS |
| `npm run catalog:check` / `command-registry:check` | PASS |
| Python suite (`pytest tests/`, SDKs per Environment above) | 697 passed, 4 skipped |
| `pytest skills/ecc-contribution-review/tests/` | 55 passed |
| JS suite (`node tests/run-all.js`) | 9545 assertions: 9542 passed, 3 failed |
| Remaining JS failures | only the 3 documented `ssh-keygen` signing assertions (no `ssh-keygen` in that sandbox either) |

The shipped archive contains a git repository whose root commit is the pinned upstream release commit `4dc322a288af0acfd76018ed51bf5bfe76eb5d2a` (ECC 2.2.3) with the Forge layer as a single commit on top, so the history-dependent assertions (`git clone --no-local`, `git archive`, Grok pinned-source verification, repo-identity fallback) run out of the box on a fresh extraction.
