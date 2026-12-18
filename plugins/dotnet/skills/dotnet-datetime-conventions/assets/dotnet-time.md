# Date and time in .NET: detail

What is not in the skill: compatibility, fine-grained conversions and an example adapter.

## Clock

- `TimeProvider` exists since .NET 8. On earlier targets, `Microsoft.Bcl.TimeProvider`; for tests, `FakeTimeProvider` (`Microsoft.Extensions.TimeProvider.Testing`). A simple double is enough if only a fixed instant is needed.
- CRON libraries: check in the author's documentation what they return when there is no next occurrence; it can be `null`.

## Zones

- Windows uses its own IDs and Linux uses IANA. Since .NET 6, Windows also accepts IANA unless it uses NLS or invariant globalization. Validate the ID on the target system.
- `TimeZoneInfo.ConvertTimeFromUtc` returns `Kind = Utc` only for UTC; for any other zone, `Unspecified`. `Unspecified` does not mean UTC.

## Persistence

- `.UtcDateTime` converts a `DateTimeOffset` to a UTC `DateTime`. `.DateTime` drops the offset: not the same.
- The CLR type does not define the SQL type: check the EF mapping and the real schema.

## Example adapter

For when a business-time provider is needed and none exists. The zone is resolved and validated when the service is registered.

```csharp
public interface IDateTimeProvider
{
    DateTime Now { get; }

    DateTimeOffset UtcNow { get; }

    DateTime ConvertFromUtc(DateTime utcDateTime);
}

public sealed class DateTimeProvider : IDateTimeProvider
{
    private readonly TimeProvider _clock;
    private readonly TimeZoneInfo _businessTimeZone;

    public DateTimeProvider(
        TimeProvider clock,
        TimeZoneInfo businessTimeZone)
    {
        ArgumentNullException.ThrowIfNull(clock);
        ArgumentNullException.ThrowIfNull(businessTimeZone);

        _clock = clock;
        _businessTimeZone = businessTimeZone;
    }

    public DateTime Now => ConvertFromUtc(UtcNow.UtcDateTime);

    public DateTimeOffset UtcNow => _clock.GetUtcNow();

    public DateTime ConvertFromUtc(DateTime utcDateTime)
    {
        if (utcDateTime.Kind != DateTimeKind.Utc)
        {
            throw new ArgumentException(
                "A UTC instant was expected.",
                nameof(utcDateTime));
        }

        return TimeZoneInfo.ConvertTimeFromUtc(
            utcDateTime,
            _businessTimeZone);
    }
}
```

## Official sources

[Choosing between DateTime and DateTimeOffset](https://learn.microsoft.com/dotnet/standard/datetime/choosing-between-datetime) ·
[TimeProvider](https://learn.microsoft.com/dotnet/standard/datetime/timeprovider-overview) ·
[testing with TimeProvider](https://learn.microsoft.com/dotnet/core/extensions/timeprovider-testing) ·
[zone IDs](https://learn.microsoft.com/dotnet/api/system.timezoneinfo.findsystemtimezonebyid) ·
[ambiguous times](https://learn.microsoft.com/dotnet/standard/datetime/resolve-ambiguous-times) ·
[EF Core and Kind](https://learn.microsoft.com/ef/core/modeling/value-conversions#specify-the-datetimekind-when-reading-dates) ·
[SQL Server types](https://learn.microsoft.com/sql/t-sql/functions/date-and-time-data-types-and-functions-transact-sql).
