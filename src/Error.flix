mod Error {
	pub enum Error with Eq,ToString {

		case DateParse(String)
		case DateInvalid((Int32,Int32,Int32))
		case YearParse(String) // "${year} not Int32"
		case MonthParse(String) // "${month} not Int32"
		case DayParse(String) // "${day} not Int32"
		
		case TimeParse(String) // "${str} not parsable as time component"
		case HourParse(String) // "${hour} not Int32"
		case MinuteParse(String) // "${minute} not Int32"
		case SecondParse(String) // "${second} not Int32"
		case SubSecondParse(String) // "${subsecond} not Int32"

		case OffsetHourParse(String) // "${hour} not Int32"
		case OffsetMinuteParse(String) // "${minute} not Int32"
		case OffsetParse(String) // "${subsecond} not Int32"

		case ZoneParse(String) // "${zone} not a supported zone"
		case MissingZone(String) // "${iana} timezone not recognised"

		case JavaException(String) // Java exception messages
	}
}
