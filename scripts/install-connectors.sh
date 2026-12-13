#!/bin/sh
# Builds each connector at the commit in refs/<repository> and installs it into .build/m2, without
# its tests: the connectors test themselves. Needed while they are not published. Java 17, Maven 3.9.
# To try another commit, edit the file under refs/. To try the code of a folder of yours, not committed
# or from a fork, give the folder, from this repository: TENAVU_ERRORS=../tenavu-errors (or
# TENAVU_LOGGER, TENAVU_AUDIT). Maven writes its target/ there.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

# install <folder>: as it is, into .build/m2.
install() {
  (cd "$1" && mvn -B -q -s "$root/.mvn/settings.xml" -gs "$root/.mvn/settings.xml" \
    -Dmaven.repo.local="$root/.build/m2" clean install -Dmaven.test.skip=true -DskipMunitTests)
}

for name in tenavu-logger tenavu-errors tenavu-audit; do
  case $name in
    tenavu-logger) folder=${TENAVU_LOGGER:-} ;;
    tenavu-errors) folder=${TENAVU_ERRORS:-} ;;
    tenavu-audit) folder=${TENAVU_AUDIT:-} ;;
  esac
  if [ -n "$folder" ]; then
    # The wrong folder would install another connector, and the tests would pass without testing yours.
    grep -q "<artifactId>$name-connector</artifactId>" "$folder/pom.xml" ||
      { echo "$folder is not a checkout of $name" >&2; exit 1; }
    install "$folder"
    echo "$name installed from the folder $folder"
    continue
  fi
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
  install "$dir"
  echo "$name installed from $ref"
done
