#!/usr/bin/env bash
# Local administrative use inside WSL. Credentials stay in the WSL service directory.
set -euo pipefail
job=${1:-fielddesk-main}
[[ "$job" == fielddesk-main || "$job" == fielddesk-test-drill ]]
server=http://127.0.0.1:8181
auth=$(mktemp)
trap 'rm -f "$auth"' EXIT
chmod 600 "$auth"
printf 'fielddesk-admin:%s' "$(cat /var/lib/fielddesk-jenkins/admin-password)" > "$auth"
cli=/var/lib/fielddesk-jenkins/cli.jar
curl --retry 45 --retry-delay 2 --retry-all-errors -fsS "$server/jnlpJars/jenkins-cli.jar" -o "$cli"
java -jar "$cli" -http -s "$server" -auth "@$auth" build "$job" -s -v
