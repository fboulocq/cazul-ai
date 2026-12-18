# Contract rules

Read when writing or changing a file in `docs/contracts/`. Templates: [HTTP](contract-http.md), [messages](contract-message.md).

1. **File:** one per interface, named with the glossary term and the format: `docs/contracts/orders.openapi.yaml`, `orders.asyncapi.yaml`.
2. **Version:** `info.version` goes up with every approved change. A change that breaks consumers opens `/v2` (a new path prefix; for messages, a new channel address) and the human approves it. The artifact's version and `/v1` are different decisions.
3. **Find:** the plan checker looks for a task's `Model` contract piece as text in the files (skill `workflow-conventions`): write `METHOD /path` in each operation's `summary`; for messages, the channel address.
4. **Examples:** one per operation or message, with real-looking values, not `string`.
5. **Names:** fields and schemas use the glossary's `In code` names.
6. **Errors:** the project's own error shape; with none, Problem Details (RFC 9457, `application/problem+json`: `type`, `title`, `status`, `detail`, `instance`). What an error may reveal is IO-04 (skill `security-baseline`). Each error code has its own example, with the same `status`.
7. **Amounts:** money and percentages are `type: string` with a `pattern` from the data model's `decimal(p,s)`, never `number`, because generators map `number` to floating point.
