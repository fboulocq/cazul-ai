# Diagram examples

Fictional. Each diagram comes with its explanation and says what it does not prove.

## Containers (C4 level 2)

```mermaid
flowchart LR
    portal["Sales Portal · application"]
    subgraph solution["Order lookup"]
        api["OrdersApi · HTTP service"]
        db[("Orders · database")]
        api -->|Query| db
    end
    portal -->|HTTPS: look up order| api
```

The portal requests the order; the API checks access and queries the database. Unapproved proposal: the diagram does not prove that access control exists.

## Sequence with failure

```mermaid
sequenceDiagram
    participant Portal as Sales Portal
    participant Api as OrdersApi
    participant Db as Orders
    Portal->>Api: Look up order
    Api->>Api: Check access
    alt Access allowed
        Api->>Db: Query order
        Db-->>Api: Result
        Api-->>Portal: Order or absence
    else Access denied
        Api-->>Portal: Denial with no data
    end
```

If the database fails, the lookup does not complete; the timeout is pending a decision.

## Text alternative

When the destination does not render Mermaid:

```text
Portal -> OrdersApi -> [access?] -- yes --> Orders -> response
                                 -- no  --> denial with no data
```
