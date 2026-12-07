# tenavu-tests

Whole Mule applications that test the [tenavu](https://github.com/tenavu) connectors, alone and
together, on Mule CE from public repositories. Each connector keeps its own unit tests; what needs a
whole application lives here. It runs on demand and blocks no pull request or release.

```bash
sh scripts/run.sh
```

Needs Java 17, Maven 3.9 and Git (`mise install`). The connectors are built from the commits in
`refs/`; change a file there to test another commit. Nothing here uses your own Maven settings or
`~/.m2`.

| Application | What it tests |
|---|---|
| `apps/errors-with-logger` | `tenavu/errors-with-logger.xml`: one `error` event per failure, written by the logger |
| `apps/errors-wrong-file` | `tenavu/errors.xml` with the logger present: the warning |
| `apps/errors-without-logger` | the logger's file without the logger: it does not build or deploy |
