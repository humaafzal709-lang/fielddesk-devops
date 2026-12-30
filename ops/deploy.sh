#!/usr/bin/env bash
set -euo pipefail
image=${1:?image required}
revision=${2:?revision required}
# Switch traffic only after the candidate answers with the expected revision.
if [[ ! -e /tmp/fielddesk-deploy.lock ]]; then touch /tmp/fielddesk-deploy.lock; fi
exec 9<"/tmp/fielddesk-deploy.lock"
flock 9
docker run -d --rm --name "fielddesk-check-$$" -p 127.0.0.1::8080 "$image" >/dev/null
trap 'docker stop "fielddesk-check-$$" >/dev/null 2>&1 || true' EXIT
port=$(docker port "fielddesk-check-$$" 8080/tcp | head -1)
check() {
  for attempt in $(seq 1 25); do
    if curl -fsS "http://$1/health.json" 2>/dev/null | grep -Fq "\"revision\":\"$revision\""; then return 0; fi
    sleep 1
  done
  return 1
}
check "$port"
old=$(docker inspect -f '{{.Image}}' fielddesk-live 2>/dev/null || true)
if [ -n "$old" ]; then docker rm -f fielddesk-live >/dev/null; fi
start() { docker run -d --restart unless-stopped --name fielddesk-live -p 127.0.0.1:8180:8080 "$1"; }
if start "$image" && check 127.0.0.1:8180; then
  curl -fsS http://127.0.0.1:8180/health.json
else
  docker rm -f fielddesk-live >/dev/null 2>&1 || true
  if [ -n "$old" ]; then start "$old"; fi
  exit 1
fi
