# Flow trace template

One row per step of the flow. Fill only what the code or a real log shows; a step you did not inspect says `Unverified`.

| Step | Code | Event today | ID available | Proven consequence | Gap |
|---|---|---|---|---|---|
| Receive | `orders/consumer:31` | «Receiving order {OrderId}» | `OrderId` | Received, not validated | — |
| Persist | `orders/repository:58` | «Saving order», **before** the commit | `OrderId` | None: nothing is logged after the commit | Cannot say it was saved |
| Publish | `orders/publisher:87` | «Order published {OrderId}» after the broker confirmed | `OrderId` | Published, not consumed | — |
| Destination | Not inspected | — | — | Unverified | Final processing unknown |
