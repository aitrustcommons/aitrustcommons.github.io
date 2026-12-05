#!/bin/bash
# Publish aitrustcommons.org to Cloudflare from the last commit.
# Builds a clean copy of HEAD (local untracked files never go up), then uploads dist/.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git archive HEAD | tar -x -C "$tmp"
echo "Publishing commit $(git rev-parse --short HEAD): $(git log -1 --format=%s)"
cd "$tmp"
npm ci --no-audit --no-fund
REQUIRE_PIECE_TEXT=1 npm run build
set -a; . ~/.secrets/cloudflare/websites.env; set +a
npx -y wrangler@4.145.0 deploy
