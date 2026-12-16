# tenavu-tests

Whole Mule applications that test the [tenavu](https://github.com/tenavu) connectors, alone and
together, on Mule CE from public repositories. Each connector keeps its own unit tests; what needs a
whole application lives here. It runs on demand and blocks no pull request or release.

```bash
sh scripts/run.sh
```

Needs Java 17, Maven 3.9 and Git (`mise install`). The first run downloads a lot. Nothing here uses your own
Maven settings or `~/.m2`.

## Test your change of a connector

The connectors are built from the commits in `refs/`, which are on the `main` of each one. To test your
own code, also before you commit it, give the folder of your clone, or of your fork's:

```bash
TENAVU_ERRORS=../tenavu-errors sh scripts/run.sh
```

`TENAVU_LOGGER` and `TENAVU_AUDIT` do the same. The connectors that you do not name still come from
`refs/`. The path starts at this repository. Maven runs `clean install` in that folder, so its `target/` is
replaced, and the version there has to be `1.0.0-SNAPSHOT`. The first lines of the output say where each
connector came from.

## What is here

| Application | What it tests |
|---|---|
| `apps/errors-with-logger` | `tenavu/errors-with-logger.xml`: one `error` event per failure, written by the logger |
| `apps/errors-wrong-file` | `tenavu/errors.xml` with the logger present: the warning |
| `apps/errors-without-logger` | the logger's file without the logger: it does not build or deploy |

The applications of `src/it/<connector>` run with maven-invoker, one invocation for each set of
properties (`invoker.properties`), checked by `verify.groovy`. Their log is `.build/it.log`, and each
application's is `target/it/<connector>/<name>/build.log`. The Mule, MUnit and Mule connector versions are in `pom.xml`; each
application's pom names the tenavu connector's version (`1.0.0-SNAPSHOT`).

| Folder | What it tests |
|---|---|
| `tenavu-audit/fail-*` | a step with no outcome, no configuration, no environment name or an unknown layer: the runtime refuses the application |
| `tenavu-errors/company-catalog` | an error catalog from a company's jar, under the application's own rows |
| `tenavu-errors/fail-*` | an invalid table and a missing environment name stop the deployment |
| `tenavu-errors/no-table`, `own-configuration` | the default table answers; the import next to the application's own configuration |
| `tenavu-logger/automatic-*` | automatic flow and call events on a runtime, and their registration |
| `tenavu-logger/company-policy`, `header-list` | a data policy from a company's jar; an own header list and a keyed hash |
| `tenavu-logger/config-element*` | the values of the global element |
| `tenavu-logger/debug-session`, `summary` | the debug session and the execution summary |
| `tenavu-logger/fail-*` | wrong properties stop the deployment |

## Three layers and the benchmark

[`layers`](layers/README.md) has three applications (experience, process and system API, with a
queue) that follow one correlation id and one error across them, in 12 scenarios, with the three
connectors as published on the Central Portal. [`bench`](bench/README.md) times the connectors against
Mule's own logger and error handler. Neither is run by `scripts/run.sh`: each README says how.

They came from `tenavu-examples`, which is now one application to import into Anypoint Studio.

They use the connectors published on the Central Portal, not `refs/` or your folder: they do not test a
change that is not published yet.

## License

Apache License 2.0, see [LICENSE](LICENSE).

## Evidence from CloudHub 2.0

[`evidence/circuit-breaker-cloudhub-2`](evidence/circuit-breaker-cloudhub-2/README.md) holds what was measured
on a real CloudHub 2.0 deployment with two replicas: the circuit breaker's state shared across replicas,
its known races, and the cost of its Object Store calls (+5.6 ms median per call). It is a record, not a
test: nothing here deploys to CloudHub.
