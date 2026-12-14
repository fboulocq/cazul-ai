# References

Links checked on 2026-12-08 (all answered 200); the claim in the last column was found on the page. The absence-of-signal alert (OBS-05) and the second alert path (OBS-08) are the kit's own application of the symptom rule, not a quote.

| Source | URL | Used for |
|---|---|---|
| The Twelve-Factor App, XI. Logs | https://12factor.net/logs | OBS-01: the app writes its event stream, unbuffered, to stdout and does not manage log files |
| W3C Trace Context | https://www.w3.org/TR/trace-context/ | OBS-02: the `traceparent` header as the portable way to carry an ID between services |
| OpenTelemetry, Observability primer | https://opentelemetry.io/docs/concepts/observability-primer/ | OBS-01, OBS-02: vocabulary of logs, traces and signals |
| OpenTelemetry, Logs data model | https://opentelemetry.io/docs/specs/otel/logs/data-model/ | OBS-01, OBS-02: the fields of a structured event, including trace correlation |
| Google SRE book, Monitoring Distributed Systems | https://sre.google/sre-book/monitoring-distributed-systems/ | OBS-03, OBS-05, OBS-06, OBS-08: alert on symptoms that need a person; the path from problem to a page |
| Prometheus, Alerting practices | https://prometheus.io/docs/practices/alerting/ | OBS-05, OBS-07: alert on symptoms rather than causes |
| Kubernetes, Liveness, readiness and startup probes | https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/ | OBS-04: liveness and readiness are different questions |
