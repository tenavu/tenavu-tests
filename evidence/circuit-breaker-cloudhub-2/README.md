# CloudHub 2.0 validation — evidence index

> **Where this came from.** Measured on 2026-09-25 with the demo application of the circuit breaker,
> then `mule4-circuit-breaker-demo-app` (now [`tenavu/tenavu-circuit-breaker-demo`](https://github.com/tenavu/tenavu-circuit-breaker-demo)),
> and the plugin under its name of then, `mule4-circuit-breaker`, in a 1.x version (`v1.1.0` was
> tagged that day at 12:52 UTC, before this run; `v2.0.0` came on 2026-11-25, and `src/main` does not
> change from `v1.1.0` to `v2.0.1`). The plugin became
> [`tenavu-circuit-breaker`](https://github.com/tenavu/tenavu-circuit-breaker) with no change to how it
> works: only its names changed (`circuit-breaker:execute` is `tenavu-circuit-breaker:execute`,
> `CIRCUIT-BREAKER:OPEN` is `TENAVU-CIRCUIT-BREAKER:OPEN`, the Object Store `circuit-breaker-state` is
> `tenavu-circuit-breaker-state`). The records below keep the names they were taken with. The trial
> account the application ran on has expired, and its address is left out.

Evidence gathered against the real CloudHub 2.0 `test` deployment
(`mule4-circuit-breaker-demo-app-test`, 2 replicas, 0.1 vCore,
`<the application URL>`), meant to prove the
`mule4-circuit-breaker` plugin's cross-replica shared state (it does not: see the correction in
`cross-replica-proof.md`), and measuring the Object Store overhead it adds. Collected 2026-09-25. The table below lists what each file proves.

No trial-account credentials or secrets are stored in this folder — only response headers, logs
and timing numbers collected with plain `curl`. The persistent Object Store has no TTL, so the
`bru58-*` circuit keys created while gathering this evidence stay stored for the life of the trial
account (expires 24/10/2026) — not a leak, just worth knowing. `bru58-` is only the prefix the
keys were created with; it is kept as-is so the records here match what was stored.

| File | What it proves |
|---|---|
| [`cross-replica-proof.md`](cross-replica-proof.md) | Both replicas answer. Its reading that the circuit opened from failures combined across replicas was revised on 2026-12-16: each replica blocked after its own fifth failure, which fits a separate state per replica (see the correction at the top of that file). What it calls a live reproduction of the plugin's documented "no cross-replica lock" race |
| [`first-write-concurrency.md`](first-write-concurrency.md) | Whether the first-concurrent-write scenario is reproducible from outside a pod — inconclusive by design, but a real anomaly consistent with it was observed and reported honestly |
| [`scenarios.md`](scenarios.md) | The README's other scenarios (business error, half-open, independent keys) repeated against CloudHub, plus one gap found: the `slow` backend mode doesn't reproduce there (Groovy scripting engine, not a plugin issue) |
| [`latency-summary.md`](latency-summary.md), [`measure-latency.sh`](measure-latency.sh), `latency-with-cb.csv`, `latency-bypass.csv` | Measured Object Store overhead: **+5.6 ms median** per `circuit-breaker:execute` call (4 Object Store operations), isolated via a bypass endpoint that shares everything except the circuit breaker itself |
