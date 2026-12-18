# Example configuration

One section per operation, with its units. The code knows the tables of each aggregate; the configuration does not list them.

- `Enabled`, `Cron` and `TimeZone`: skill `dotnet-background-services`.
- `Units`: skill `dotnet-archive-and-purge`.
- The numbers are examples: measure them, do not copy them.

```json
"Archive": {
  "Enabled": false,
  "Cron": "0 3 * * *",
  "TimeZone": "America/Argentina/Buenos_Aires",
  "Units": {
    "Order": {
      "RetentionDays": 10,
      "BatchSize": 10,
      "DelayBetweenBatchesSeconds": 5,
      "CommandTimeoutSeconds": 60
    }
  }
},
"HistoryPurge": {
  "Enabled": false,
  "Cron": "0 6 * * *",
  "TimeZone": "America/Argentina/Buenos_Aires",
  "Units": {
    "OrderHistory": {
      "RetentionDays": 30,
      "BatchSize": 25,
      "DelayBetweenBatchesSeconds": 5,
      "CommandTimeoutSeconds": 60
    },
    "IntegrationPayload": {
      "RetentionDays": 3,
      "BatchSize": 1000,
      "DelayBetweenBatchesSeconds": 1,
      "CommandTimeoutSeconds": 30
    }
  }
}
```
