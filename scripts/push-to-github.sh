#!/usr/bin/env bash
# push-to-github.sh — one command to create the GitHub repository and push.
#
# Requires two environment variables:
#   GH_USERNAME   your GitHub username
#   GH_TOKEN      a Personal Access Token with:
#                   - classic PAT:              `repo` scope
#                   - fine-grained PAT:         "Administration: read/write"
#                                               + "Contents: read/write"
#                 Create one at https://github.com/settings/tokens
#                 (short expiry recommended)
#
# Optional:
#   GH_REPO       repository name (default: ECC-Forge)
#   GH_PRIVATE    set to "true" to create a private repository
#
# Usage:
#   GH_USERNAME=jane GH_TOKEN=ghp_xxxx ./scripts/push-to-github.sh
#
# What it does:
#   1. creates the repository via the GitHub API if it does not exist
#   2. sets description and topics
#   3. fills the owner placeholders (CODEOWNERS, CITATION.cff, README)
#      and commits the change
#   4. pushes branch main and tag v1.0.0
#
# Token hygiene: the token is read only from the environment, never
# echoed, never written to a file, and never stored in .git/config.

set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

GH_USERNAME="${GH_USERNAME:-}"
GH_TOKEN="${GH_TOKEN:-}"
GH_REPO="${GH_REPO:-ECC-Forge}"
GH_PRIVATE="${GH_PRIVATE:-false}"

[ -n "$GH_USERNAME" ] || die "GH_USERNAME is not set."
[ -n "$GH_TOKEN" ] || die "GH_TOKEN is not set. Create one at https://github.com/settings/tokens"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
[ -d .git ] || die "no git repository at $ROOT"

API="https://api.github.com"
AUTH="Authorization: token ${GH_TOKEN}"

echo "==> [1/5] Checking whether ${GH_USERNAME}/${GH_REPO} exists"
code=$(curl -s -o /dev/null -w '%{http_code}' \
    -H "$AUTH" "${API}/repos/${GH_USERNAME}/${GH_REPO}") || true

if [ "$code" = "200" ]; then
    echo "    repository already exists — reusing it"
elif [ "$code" = "404" ]; then
    echo "    creating repository ${GH_USERNAME}/${GH_REPO}"
    private_flag=$([ "$GH_PRIVATE" = "true" ] && echo true || echo false)
    curl -s -f -H "$AUTH" -X POST "${API}/user/repos" \
        -d '{
          "name": "'"${GH_REPO}"'",
          "description": "Curated, catalog-first edition of the ECC agent harness operating system — 328 skills, 99 commands, 22 rule stacks, 72 agents.",
          "private": '"${private_flag}"',
          "has_issues": true,
          "has_wiki": false,
          "auto_init": false
        }' -o /dev/null || die "repository creation failed (check token scopes)"
else
    die "GitHub API returned ${code} (token valid? scopes correct?)"
fi

echo "==> [2/5] Setting repository topics"
curl -s -f -H "$AUTH" -X PUT "${API}/repos/${GH_USERNAME}/${GH_REPO}/topics" \
    -H "Accept: application/vnd.github+json" \
    -d '{"names":["ai-agents","agent-harness","claude-code","skills","tdd","code-review"]}' \
    -o /dev/null || echo "    (topics skipped — non-fatal)"

echo "==> [3/5] Filling owner placeholders"
if grep -qr "your-username\|<your-fork-url>\|<url-del-tuo-fork>" .github/CODEOWNERS CITATION.cff docs/FORGE-OVERVIEW.md README.it-IT.md 2>/dev/null; then
    sed -i "s|your-username|${GH_USERNAME}|g" .github/CODEOWNERS CITATION.cff docs/FORGE-OVERVIEW.md
    sed -i "s|<your-fork-url>|https://github.com/${GH_USERNAME}/${GH_REPO}.git|g" docs/FORGE-OVERVIEW.md
    sed -i "s|<url-del-tuo-fork>|https://github.com/${GH_USERNAME}/${GH_REPO}.git|g" README.it-IT.md
    git add .github/CODEOWNERS CITATION.cff docs/FORGE-OVERVIEW.md README.it-IT.md
    git commit -q -m "chore: set owner to @${GH_USERNAME} in CODEOWNERS, CITATION and concise READMEs" \
        || echo "    (nothing to commit)"
    echo "    placeholders replaced with ${GH_USERNAME}"
else
    echo "    already filled"
fi

echo "==> [4/5] Configuring remote origin"
if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "https://github.com/${GH_USERNAME}/${GH_REPO}.git"
else
    git remote add origin "https://github.com/${GH_USERNAME}/${GH_REPO}.git"
fi

echo "==> [5/5] Pushing main and tags"
# Note: history is shared with upstream affaan-m/ECC (full ECC history plus
# the single Forge commit). The first push transfers ~80 MB — this is
# expected for a true fork with upstream history.
# GIT_ASKPASS returns the token from the environment at runtime:
# no secret is written to any file or stored in the git config.
ASKPASS="$(mktemp)"
printf '#!/bin/sh\necho "$GH_TOKEN"\n' > "$ASKPASS"
chmod +x "$ASKPASS"
trap 'rm -f "$ASKPASS"' EXIT

GIT_ASKPASS="$ASKPASS" GIT_TERMINAL_PROMPT=0 \
    git push -u origin main --tags

echo
echo "Done: https://github.com/${GH_USERNAME}/${GH_REPO}"
echo "Next (optional): enable branch protection on main with required"
echo "status checks 'catalog-freshness' and 'structure' / 'catalog'."
