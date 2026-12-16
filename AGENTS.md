# tenavu-tests: project context

Mule applications that test the tenavu connectors on Mule CE.

## Technology

Stack: Mule 4, MUnit, Maven
Delivery: E reference
Integration branch: `main`
Spec: none
Tracker: Linear brunosouzas, team SW, label mulesoft
Approver: brunosouzas
Docs: README.md, AGENTS.md; external: brain vault 10-personal/projects/mulesoft/tenavu/

- Test: `sh scripts/run.sh` (`apps/` one by one, then `src/it` with maven-invoker)
- Three layers: `sh layers/scripts/build.sh`, then `docker compose -f layers/compose.yaml up --build -d`, `sh layers/scripts/scenarios.sh`, `sh layers/scripts/fetch-contract.sh` and `uv run --with jsonschema python layers/scripts/check.py` (`layers/README.md`)
- Deliver and verify: nothing is delivered

## Rules

- Mule CE and public repositories only: no credential, licence or enterprise artifact.
- It blocks no pull request or release of a connector.
- The connectors come from Maven Central, at the versions in `pom.xml` and in the poms of `apps/`, `layers/` and
  `bench/`. Move them after a release that these applications test, and run the suite. Unreleased code is tested
  from a folder (`TENAVU_<CONNECTOR>=<folder>`, README).
- The circuit breaker asks for Mule 4.9.1; its applications pin that runtime while the others run on `mule.version`.
