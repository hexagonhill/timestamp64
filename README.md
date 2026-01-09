# Timestamp64

Is a flix[http://flix.dev] module for basic date/time handling.

Timestamp64 stores date/time information as 64bit integer for simple marshalling and arithmetic.
It represents a count of constant time periods - named Ticks in package - from an Epoch. The package implements two Epochs: Zero, Unix and time periods of day,second,millisecond and lastly nanosecond. Epoch and Ticks are traits to allow the creating new ones. The package is timezone aware but Ticks are always in the UTC timezone.

Timezone offsets are obtained from the Java runtime. These offsets reflect local daylight savings conversions.

The string format resembles ISO8061 but doesn't adhere to the standard. It is extended like RFC9557 to include timezone information. It is somewhat rigid requiring both offset and timezone as only having date,time,timezone is ambiguous during the hour clocks are moved back at the end of daylight savings; Repeating the same time. The time components of hours,minutes,seconds is not limited to 24hr,60min,60sec; Positive Int32 is acceptable. Read tests for examples.

The module doesn't contain a duration/time_diff type - only a Timestamp64 - this can make arithmetic on dates feel unintuitive. Given dates are stored as time from an epoch, think of the Epoch date as zero on a number line.

Contains functionality to try convert some date strings to year-month-day. The behavior is undefined when date is ambiguous Eg. "1-2-3", also if input values are outside calendar algorithm ranges and integer overflows.

### Security
Uses java.time.* interop for calculating timezone offsets. Not aware of how java achieves this but generally it is via using https://www.iana.org/time-zones 

### flix.toml dependency
```toml
[dependencies]
"github:hexagonhill/timestamp64" = { version = "1.0.0", security = "unrestricted" }
...
```





