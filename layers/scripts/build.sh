#!/bin/sh
# Builds the three layers and the benchmark (Java 17, Maven 3.9: `mise install`). The connectors are the SNAPSHOTs
# of the Central Portal; the first build downloads everything and takes a while.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
# A local repository of their own: scripts/install-connectors.sh installs the commits of refs/ under
# the same 1.0.0-SNAPSHOT version, which would hide the published ones these applications use.
repo="$root/.build/m2-layers"
for app in layers/orders-sys-api layers/orders-prc-api layers/orders-exp-api bench; do
  mvn -B -ntp -Dmaven.repo.local="$repo" -f "$app/pom.xml" clean package
  echo "built $app"
done
