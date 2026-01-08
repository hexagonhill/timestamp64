mod Timestamp64 {
	mod Time {
		use Error.Error
		use Timestamp64.Zone

		mod Offset {
			use Error.Error

			pub def fromString(str: String): Result[Error,Int32] = match str {
				case "Z" => Ok(0)
				case ""  => Ok(0)
				case _   =>	match String.splitOn(substr=":",str)
				{
					case hours::minutes::Nil =>
						forM(
							h <- Option.toOk(Error.OffsetHourParse(hours),Option.flatMap(x -> if(x >= -12 and x <= 14) Some(x) else None,(FromString.fromString(hours):Option[Int32])));
							m <- Option.toOk(Error.OffsetMinuteParse(minutes),Option.flatMap(x -> if(x >= 0 and x <= 59) Some(x) else None,(FromString.fromString(minutes):Option[Int32])))
						)yield h*3600+m*60

					case _ => Err(Error.OffsetParse(str))
				}
			}
		}
		 
		pub def fromWithDefault(str: String, d: Int32): Option[Int32] = match str {case "" => Some(d) case _ => FromString.fromString(str)}
	
		pub def fromString(str: String): Result[Error,(Int32,Int32,Int32,Int32,Int32,Zone)] = fromStringSub(str,x -> x)

		pub def fromStringSub(str: String, subsec:String -> String): Result[Error,(Int32,Int32,Int32,Int32,Int32,Zone)] =
			let isMatch = (Regex.isMatch(regex"^(-?\\d{1,10})(:(\\d{1,10})(:(\\d{1,10}))?)?(\\.(\\d{1,10}))?(Z|[+-](((0[0-9]|1[0-3]):[0-5][0-9])|14:00)(\\[(.{1,32})\\]))?",str));
			let cap = Regex.capture(regex"^(-?\\d{1,10})(:(\\d{1,10})(:(\\d{1,10}))?)?(\\.(\\d{1,10}))?(Z|([+-]((\\d{1,2}):(\\d{1,2})))(\\[(.{1,32})\\]))?",str);
		
			let r = match cap {
		        case h::_::m::_::s::_::ss::_::o::_::_::_::_::z::Nil =>
				forM(
					hours <- Option.toOk(Error.HourParse(h),fromWithDefault(h,0));
					minutes <- Option.toOk(Error.MinuteParse(m),fromWithDefault(m,0));
					seconds <- Option.toOk(Error.SecondParse(s),fromWithDefault(s,0));
					subSeconds <- Option.toOk(Error.SubSecondParse(ss),fromWithDefault(subsec(ss),0));
					offset <- Offset.fromString(o);
					zone <- Option.toOk(Error.ZoneParse(z),(FromString.fromString(z):Option[Zone]))
				) yield (hours,minutes,seconds,subSeconds,offset,zone) 
				case _ => Err(Error.TimeParse(str)) 
			};
		
			if (isMatch or Result.isErr(r)) r else Err(Error.TimeParse(str))
	}
}
