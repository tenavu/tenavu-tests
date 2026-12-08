#!/bin/sh
# Builds each connector at the commit in refs/<repository> and installs it into .build/m2, without
# its tests: the connectors test themselves. Needed while they are not published. Java 17, Maven 3.9.
# To try another commit, edit the file under refs/.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
for name in tenavu-logger tenavu-errors tenavu-audit; do
  ref=$(cat "$root/refs/$name")
  case $ref in *[!0-9a-f]*) echo "refs/$name is not a commit SHA" >&2; exit 1 ;; esac
  [ "${#ref}" -eq 40 ] || { echo "refs/$name is not a full commit SHA" >&2; exit 1; }
  dir="$root/.build/$name"
  [ -d "$dir/.git" ] || git clone -q "https://github.com/tenavu/$name.git" "$dir"
  git -C "$dir" fetch -q origin
  # By SHA too: a pinned commit may be on no branch any more (a squashed pull request).
  git -C "$dir" fetch -q origin "$ref"
  git -C "$dir" checkout -q --force --detach "$ref"
  git -C "$dir" clean -qfdx
  (cd "$dir" && mvn -B -q -s "$root/.mvn/settings.xml" -gs "$root/.mvn/settings.xml" \
    -Dmaven.repo.local="$root/.build/m2" clean install -Dmaven.test.skip=true -DskipMunitTests)
  echo "$name installed from $ref"
done
