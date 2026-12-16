# Does tenavu-circuit-breaker share its state across CloudHub 2.0 replicas?

Measured on 2026-12-16 with a throwaway application, [`app/`](app), built from public repositories
on Mule CE and deployed to CloudHub 2.0 (Mule 4.9.17 LTS, Java 17, 2 replicas of 0.1 vCore,
`Cloudhub-US-East-2`, a trial organisation) with [`deploy.sh`](deploy.sh). It was deleted the same
day. Runs 1 to 3 used version 2.1.0; run 4 used 2.1.1, which fixes the failure of run 2. It has two endpoints, and each answer names the replica that gave it:

- `GET /cb/{key}?mode=fail`: one call through `tenavu-circuit-breaker:execute` (window 5,
  minimum 5 calls, more than 50 % failures, open for 60 s) around a backend that always fails: `502`
  when the call failed, `503` when the circuit blocked it.
- `GET /control/{key}`: adds one to a counter in a persistent store of the Object Store connector.
  It tells whether the platform shares a persistent store at all, apart from the connector.

[`calls.sh`](calls.sh) sends 20 calls to each, one after another, each on a new connection, with a
new key per run. The same application ran four times, with only the deployment settings or the connector's
version changed.

## Result

| Run | Deployment | Control counter | Circuit breaker |
|---|---|---|---|
| [run1](out/run1.tsv) | default | **Not shared**: one replica counted 1 to 12, the other 1 to 8 | **Not shared**: each replica blocked after its own fifth failure (mx8lw: calls 1, 2, 4, 5, 6, blocked from 7; qpzmt: 3, 9, 10, 12, 13, blocked from 14) |
| [run2](out/run2-osv2.tsv) | Object Store v2 on | Shared: 1 to 20 across both | **Every call failed**, `500` `MULE:UNKNOWN`: "Could not serialize object", `InaccessibleObjectException` on `java.util.BitSet.words` ([excerpt](out/run2-osv2-error.txt)) |
| [run3](out/run3-clustered.tsv) | Clustering on | Shared: 1 to 20 across both | **Shared**: 5 failures (four on 8tr5x, one on rbr76), then every call blocked on both replicas; call 8, on rbr76, blocked after that replica had seen 1 failure |
| [run4](out/run4-osv2-2.1.1.tsv) | Object Store v2 on, connector 2.1.1 | Shared: 1 to 20 across both | **Shared**: 5 failures (four on 8gn7q, one on jgg9n), then every call blocked on both replicas; call 6, on jgg9n, blocked after that replica had seen 1 failure |

What it means:

- **By default, CloudHub 2.0 does not share the connector's state between replicas.** Neither the
  connector's store nor a plain persistent store is shared. This matches MuleSoft's documentation:
  replicas share Object Stores with [clustering](https://docs.mulesoft.com/cloudhub-2/ch2-clustering)
  or with [Object Store v2](https://docs.mulesoft.com/object-store/osv2-guide).
- **With clustering, the state is shared.** A circuit opened by failures on one replica blocks the
  other.
- **With Object Store v2, 2.1.0 does not work, and 2.1.1 does.** 2.1.0 kept the window in a
  `java.util.BitSet`; the serializer Object Store v2 uses cannot read that class on Java 17, so every
  call through the scope failed. 2.1.1 keeps it in a `long[]`, and the state is then shared.

Not measured here: the time each call adds, many replicas, load. The earlier run, on a 1.x version
under the old name, is [`../circuit-breaker-cloudhub-2`](../circuit-breaker-cloudhub-2/README.md).

## Run it again

Needs Java 17, Maven 3.9, an Anypoint organisation with a Connected App, and Maven settings whose
server `anypoint-exchange-v3` holds it (`~~~Client~~~` and `<client id>~?~<secret>`).

```sh
export ANYPOINT_CLIENT_ID_AND_SECRET='<client id>~?~<secret>' MAVEN_SETTINGS=<your settings> CLOUDHUB_ENVIRONMENT=<environment>
sh deploy.sh <application name>                 # OSV2=true or CLUSTERED=true for the other runs
python3 -I chapp.py replicas <application name> # wait for APPLIED RUNNING, both STARTED
sh calls.sh <public URL> <run name>             # writes out/<run name>.tsv
python3 -I chapp.py delete <application name>   # the URL has no authentication
```
