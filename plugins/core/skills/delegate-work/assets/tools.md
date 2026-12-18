# Tools

| To | Role | Invocation |
|---|---|---|
| Claude (subagent) | Any | `Agent` with `subagent_type` of the role's agent (`cazul-ai:implementer`, `cazul-ai:reviewer` or `cazul-ai:researcher`), `model` equal to the `model` field of `agent-routing.json`, and `effort`. This call accepts only the model alias (that is why the rows carry aliases) |
| The same executor (step 4 exception) | Implement / Review / Research | `SendMessage` with its ID |

Active session: `claude auth status`.
