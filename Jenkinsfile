pipeline {
  agent any
  options { disableConcurrentBuilds(); skipDefaultCheckout(true); timestamps() }
  triggers { pollSCM('H/5 * * * *') }
  stages {
    stage('Checkout') { steps { checkout scm; script { env.REVISION = sh(script: 'git rev-parse HEAD', returnStdout: true).trim() } } }
    stage('Dependencies') { steps { sh 'npm ci --offline' } }
    stage('Build') { steps { sh 'npm run build' } }
    stage('Test') { steps { sh 'npm test' } }
    stage('Docker build') { steps { sh 'docker build --build-arg REVISION=$REVISION -t localhost:5180/fielddesk:$REVISION .' } }
    stage('Publish') { steps { sh 'docker push localhost:5180/fielddesk:$REVISION' } }
    stage('Deploy') { steps { sh 'docker pull localhost:5180/fielddesk:$REVISION && bash ops/deploy.sh localhost:5180/fielddesk:$REVISION $REVISION' } }
    stage('Verify') { steps { sh 'curl -fsS http://127.0.0.1:8180/health.json | grep -F "$REVISION"' } }
  }
}
