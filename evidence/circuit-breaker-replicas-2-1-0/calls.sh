#!/bin/sh
# Sends the calls of one run, one after another, each on a new connection, and writes one line per
# call: the time, the call's number, the replica that answered, the status and the result.
#   sh calls.sh <public URL> <run name>     writes out/<run name>.tsv
# The control counts in a persistent store of the Object Store connector; the circuit uses its own
# key per run, so no run sees another's state.
set -eu
url=${1%/}; run=${2:?run name}
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$here/out"
out="$here/out/$run.tsv"
printf 'time\tcall\tpath\treplica\tstatus\tbody\n' > "$out"
call() {
  n=$1; path=$2
  t=$(python3 -I -c 'import datetime as d; print(d.datetime.now(d.timezone.utc).strftime("%H:%M:%S.%f")[:-3])')
  body=$(curl -s -H 'Connection: close' -D "$here/out/.h" -o - "$url$path")
  status=$(head -1 "$here/out/.h" | awk '{print $2}')
  replica=$(tr -d '\r' < "$here/out/.h" | awk -F': ' 'tolower($1)=="x-replica"{print $2}')
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$t" "$n" "$path" "$replica" "$status" "$body" >> "$out"
}
i=1; while [ $i -le 20 ]; do call $i "/control/ctl-$run"; i=$((i+1)); done
i=1; while [ $i -le 20 ]; do call $i "/cb/cb-$run?mode=fail"; i=$((i+1)); done
rm -f "$here/out/.h"
cat "$out"
