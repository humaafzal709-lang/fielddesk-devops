#!/usr/bin/env bash
# Run as root inside a dedicated WSL Ubuntu lab with Docker, Java 21, node and npm.
set -euo pipefail
jhome=/var/lib/fielddesk-jenkins
id fielddesk-ci >/dev/null 2>&1 || useradd --system --create-home --home-dir "$jhome" --shell /usr/sbin/nologin fielddesk-ci
install -d "$jhome"/{plugins,init.groovy.d}
if [ ! -e "$jhome/jenkins.war" ]; then
  cid=$(docker create jenkins/jenkins:lts-jdk21)
  docker cp "$cid:/usr/share/jenkins/jenkins.war" "$jhome/jenkins.war"
  docker rm "$cid" >/dev/null
fi
if [ ! -e "$jhome/plugins/workflow-aggregator.jpi" ]; then
  docker run --rm -u 0 -v "$jhome/plugins:/plugins" jenkins/jenkins:lts-jdk21 jenkins-plugin-cli --plugin-download-directory /plugins --plugins workflow-aggregator git timestamper
fi
if [ ! -s "$jhome/admin-password" ]; then (umask 077; openssl rand -hex 32 > "$jhome/admin-password"); fi
install -m 0644 "$(dirname "$0")/jenkins-init.groovy" "$jhome/init.groovy.d/fielddesk.groovy"
chown -R fielddesk-ci:fielddesk-ci "$jhome"
chmod 700 "$jhome"
cat >/etc/systemd/system/fielddesk-jenkins.service <<'UNIT'
[Unit]
Description=Fielddesk loopback Jenkins
After=docker.service
Requires=docker.service
[Service]
User=fielddesk-ci
SupplementaryGroups=docker
Environment=JENKINS_HOME=/var/lib/fielddesk-jenkins
WorkingDirectory=/var/lib/fielddesk-jenkins
ExecStart=/usr/bin/java -Djava.net.preferIPv4Stack=true -Xmx768m -Djenkins.install.runSetupWizard=false -jar /var/lib/fielddesk-jenkins/jenkins.war --httpListenAddress=127.0.0.1 --httpPort=8181
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now fielddesk-jenkins
