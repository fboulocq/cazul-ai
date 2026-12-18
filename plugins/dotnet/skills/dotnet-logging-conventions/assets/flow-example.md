# Example: a flow you can read end to end

Each message follows the pattern **operation + reference: result. What follows.** With the same ID at every stage, filtering by that ID tells the whole story.

## Before

```text
10:02:01 INF Processing
10:02:02 INF Saved OK
10:02:02 ERR Failed here: The operation has timed out
10:02:32 INF Done
```

Which order? What failed: saving, publishing, something else? Was it lost or retried? Is «Done» success or failure? Without the code, nobody knows.

## After

```text
10:02:01 INF [1001 OrderReceived]  Order 12345 received from Web Store. Validating before saving.
10:02:01 INF [1002 OrderValidated] Order 12345 validated: 3 items, total 15,200. Saving.
10:02:02 INF [1003 OrderSaved]     Order 12345 saved with internal Id 9876. Publishing to Logistics.
10:02:02 ERR [1004 PublishFailed]  Could not publish order 12345 to Logistics (attempt 1 of 3): timeout. Retrying in 30 s.
10:02:32 INF [1005 OrderPublished] Order 12345 published to Logistics (attempt 2 of 3). Confirmation pending.
```

- Each line says the stage, what happened and what comes next.
- The error is not the end: it says it retries, and the next event shows how it ended.
- «Published» does not say «processed»: the Logistics confirmation is another event, from another component.
- The `EventId` lets you count or alert by event type without depending on the text.

## Code

```csharp
internal static class OrderLogEvents
{
    public static readonly EventId OrderReceived = new(
        1001,
        nameof(OrderReceived));

    public static readonly EventId PublishFailed = new(
        1004,
        nameof(PublishFailed));
}
```

```csharp
_logger.LogInformation(
    OrderLogEvents.OrderReceived,
    "Order {OriginOrderId} received from {Source}. Validating before saving.",
    originOrderId,
    source);
```

```csharp
_logger.LogError(
    OrderLogEvents.PublishFailed,
    exception,
    "Could not publish order {OriginOrderId} to {Destination} " +
    "(attempt {Attempt} of {MaxAttempts}): {Reason}. " +
    "Retrying in {RetryDelaySeconds} s.",
    originOrderId,
    destination,
    attempt,
    maxAttempts,
    reason,
    retryDelaySeconds);
```

`OriginOrderId`, `Destination` and `Attempt` stay as fields to filter by; the text stays readable for whoever scans the list. `EventId` numbers follow the repo's range.
