#!/bin/sh
# Installs the connectors given as folders (scripts/install-connectors.sh) and runs every application on
# Mule CE. An application of apps/ whose folder holds expected-failure must fail to deploy, with that
# text in its log.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
sh scripts/install-connectors.sh
# The versions of the connectors installed from a folder, as -D options; empty when all come from Central.
versions=$(cat .build/connector-versions)
failed=
for app in apps/*/; do
  app=${app%/}
  log="$root/.build/$(basename "$app").log"
  if mvn -B -ntp $versions -f "$app/pom.xml" clean test >"$log" 2>&1; then result=passed; else result=failed; fi
  if [ -f "$app/expected-failure" ]; then
    if [ $result = failed ] && grep -q -f "$app/expected-failure" "$log"; then result=passed; else result=failed; fi
  fi
  echo "$result: $app ($log)"
  [ $result = passed ] || failed=yes
done
# The applications of src/it (invoker): each one's log is target/it/<connector>/<name>/build.log.
log="$root/.build/it.log"
if mvn -B -ntp $versions clean verify >"$log" 2>&1; then result=passed; else result=failed; failed=yes; fi
echo "$result: src/it ($log)"
[ -z "$failed" ]
