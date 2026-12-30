#!/usr/bin/env bash
# Pull a successful public release into the shared WSL Docker target.
set -euo pipefail
repo=https://github.com/humaafzal709-lang/fielddesk-devops.git
site=https://humaafzal709-lang.github.io/fielddesk-devops
rev=$(curl -fsS "$site/health.json?check=$(date +%s)" | python3 -c 'import json,sys; print(json.load(sys.stdin)["revision"])')
[[ "$rev" =~ ^[0-9a-f]{40}$ ]]
cache=/var/lib/fielddesk-sync
mkdir -p "$cache"
if [[ -f "$cache/last" && "$(cat "$cache/last")" == "$rev" ]]; then exit 0; fi
if [[ ! -d "$cache/source/.git" ]]; then git clone "$repo" "$cache/source"; fi
cd "$cache/source"
git fetch origin main
git merge-base --is-ancestor "$rev" origin/main
git checkout --detach "$rev"
docker build --build-arg REVISION="$rev" -t "localhost:5180/fielddesk:$rev" .
docker push "localhost:5180/fielddesk:$rev"
bash ops/deploy.sh "localhost:5180/fielddesk:$rev" "$rev"
echo "$rev" > "$cache/last"
