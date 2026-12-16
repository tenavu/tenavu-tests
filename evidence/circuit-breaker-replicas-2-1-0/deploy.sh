#!/bin/sh
# Publishes app/ to the organisation's Exchange and deploys it to CloudHub 2.0 with 2 replicas.
#   [OSV2=true] [CLUSTERED=true] ANYPOINT_CLIENT_ID_AND_SECRET='<client id>~?~<secret>' MAVEN_SETTINGS=<your settings> CLOUDHUB_ENVIRONMENT=<env> sh deploy.sh <application name>
# WARNING: the application gets a public URL with NO authentication. Delete it after the run
# (python3 -I chapp.py delete <application name>).
set -eu
: "${MAVEN_SETTINGS:?set MAVEN_SETTINGS}" "${CLOUDHUB_ENVIRONMENT:?set CLOUDHUB_ENVIRONMENT}"
name=${1:?application name}
here=$(cd "$(dirname "$0")" && pwd)
helper="$here/../../layers/scripts/cloudhub.py"
org=$(python3 -I "$helper" org-id)
work="$here/../../.build/breaker-replicas"
rm -rf "$work" && mkdir -p "$work"
cp -R "$here/app/pom.xml" "$here/app/mule-artifact.json" "$here/app/src" "$work/"
# Exchange only takes an asset under the organisation's id as its groupId.
sed "s|<groupId>com.tenavu.examples</groupId>|<groupId>$org</groupId>|" "$work/pom.xml" > "$work/pom.tmp" && mv "$work/pom.tmp" "$work/pom.xml"
run() {
  mvn -B -ntp -q -s "$MAVEN_SETTINGS" -Dmaven.repo.local="$here/../../.build/m2-breaker" -f "$work/pom.xml" -Pcloudhub clean deploy \
    -Danypoint.org="$org" -Dcloudhub.environment="$CLOUDHUB_ENVIRONMENT" -Dcloudhub.application="$name" -Dcloudhub.osv2="${OSV2:-false}" -Dcloudhub.clustered="${CLUSTERED:-false}" "$@"
}
run
run -DmuleDeploy
python3 -I "$helper" url "$name"
