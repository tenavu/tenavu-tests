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
- Deliver and verify: nothing is delivered

## Rules

- Mule CE and public repositories only: no credential, licence or enterprise artifact.
- It blocks no pull request or release of a connector.
