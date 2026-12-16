#!/bin/sh
# The applications use the tenavu connectors of Maven Central, at the versions in pom.xml (and in each
# pom of apps/). To test the code of a folder of yours instead, not committed or from a fork, give the
# folder, from this repository: TENAVU_ERRORS=../tenavu-errors (or TENAVU_LOGGER, TENAVU_AUDIT,
# TENAVU_CIRCUIT_BREAKER). Maven runs clean install there, without its tests (the connectors test
# themselves), into .build/m2, and this script writes the folder's version to .build/connector-versions
# as -D options, which scripts/run.sh passes to every build. Java 17, Maven 3.9.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
mkdir -p .build
versions="$root/.build/connector-versions"
: >"$versions"

for name in tenavu-logger tenavu-errors tenavu-audit tenavu-circuit-breaker; do
  case $name in
    tenavu-logger) folder=${TENAVU_LOGGER:-} ;;
    tenavu-errors) folder=${TENAVU_ERRORS:-} ;;
    tenavu-audit) folder=${TENAVU_AUDIT:-} ;;
    tenavu-circuit-breaker) folder=${TENAVU_CIRCUIT_BREAKER:-} ;;
  esac
  if [ -z "$folder" ]; then
    echo "$name from Maven Central"
    continue
  fi
  # The wrong folder would install another connector, and the tests would pass without testing yours.
  grep -q "<artifactId>$name-connector</artifactId>" "$folder/pom.xml" ||
    { echo "$folder is not a checkout of $name" >&2; exit 1; }
  # The applications of src/it cache artifacts from mulesoft-public, which the connectors do not declare,
  # and Maven 3.9 refuses to reuse them for a connector's build; without the tracking file it does.
  mvn="mvn -B -q -s $root/.mvn/settings.xml -gs $root/.mvn/settings.xml -Dmaven.repo.local=$root/.build/m2
    -Daether.enhancedLocalRepository.trackingFilename=_none"
  version=$(cd "$folder" && $mvn help:evaluate -Dexpression=project.version -DforceStdout)
  installed="$root/.build/m2/com/tenavu/$name-connector/$version"
  # The copy of an earlier run goes first, or a failed install would leave it to be tested.
  rm -rf "$installed"
  (cd "$folder" && $mvn clean install -Dmaven.test.skip=true -DskipMunitTests)
  # Maven writes this file for what it installs, not for what it downloads.
  [ -f "$installed/maven-metadata-local.xml" ] ||
    { echo "$folder did not install $name-connector $version" >&2; exit 1; }
  echo "-D$name.version=$version" >>"$versions"
  echo "$name $version installed from the folder $folder"
done
