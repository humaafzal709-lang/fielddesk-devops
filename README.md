# Fielddesk
A browser-based personal task board. Create and prioritize tasks, complete or reopen them, filter the board, and remove finished work. Data persists in localStorage for each browser and site origin.

## Run
Use Node 22 or newer. Run `npm ci --offline`, `npm test`, `npm run build`, then `npm start`. Open http://localhost:8080. PORT controls the listening port. Set REVISION at build time to identify the release in /health.json.

## Delivery
Jenkins polls main, runs validation, builds a Docker image, publishes to the WSL registry and deploys it to port 8180. GitHub Actions validates pushes and pull requests on hosted Ubuntu. Its release workflow packages main, publishes to GHCR and deploys the site to Pages. The WSL sync script mirrors the verified Pages revision into the same container target. Both paths check the release revision. The WSL scripts require Bash, Git, curl, Python 3 and Docker. The Jenkins agent also requires Node, npm and access to the loopback Docker registry on port 5180.

## Demo
Open the [public board](https://humaafzal709-lang.github.io/fielddesk-devops/), enter a task, mark it complete, open Done and refresh the page. To inspect a release open health.json alongside the board. To recover a local release, pass its retained registry tag and full commit SHA to ops/deploy.sh.
