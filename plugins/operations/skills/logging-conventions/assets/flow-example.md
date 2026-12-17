# Example: a flow that reads end to end

Each message follows **operation + reference: result. What follows.** With the same ID in every stage, filtering by it tells the whole story.

## Before

```text
10:02:01 INFO  Processing
10:02:02 INFO  Saved OK
10:02:02 ERROR Failed here: The operation has timed out
10:02:32 INFO  Done
```

Which order? What failed: saving, publishing, something else? Was it lost or retried? Is «Done» a success or an error? Without the code, you cannot tell.

## After

```text
10:02:01 INFO  [OrderReceived]  Order 12345 received from Web Store. Validating before saving.
10:02:01 INFO  [OrderValidated] Order 12345 validated: 3 items, total 15200. Saving.
10:02:02 INFO  [OrderSaved]     Order 12345 saved with internal id 9876. Publishing to Logistics.
10:02:02 ERROR [PublishFailed]  Could not publish order 12345 to Logistics (attempt 1 of 3): timeout. Retrying in 30 s.
10:02:32 INFO  [OrderPublished] Order 12345 published to Logistics (attempt 2 of 3). Confirmation is still pending.
```

- Each line says the stage, what happened and what comes next.
- The error is not the end: it says it will be retried and the next event shows how it ended.
- «Published» does not say «processed»: Logistics' confirmation is another event, from another component.
- The event name allows counting or alerting by type without depending on the text.

## Code

Fixed text with the values in named fields, in two structured loggers: structlog (Python) and pino (Node). The fields (`order_id`, `destination`, `attempt`) stay filterable and no value is concatenated into the text. «After» is the flow written out for reading, not what these calls print.

```python
logger.error(
    "Could not publish order to destination. Retrying.",
    event="PublishFailed",
    order_id=order_id,
    destination=destination,
    attempt=attempt,
    max_attempts=max_attempts,
    reason=reason,
    retry_delay_seconds=retry_delay_seconds,
    exc_info=exception,
)
```

```typescript
logger.error(
  { event: "PublishFailed", orderId, destination, attempt, maxAttempts, reason, retryDelaySeconds, err: exception },
  "Could not publish order to destination. Retrying.",
);
```
