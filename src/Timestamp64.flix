enum Timestamp64[epoch,tick](epoch,tick,Timestamp64.Zone)

instance ToString[Timestamp64[e,t]] with Timestamp64.Epoch[e], Timestamp64.Tick[t] {
	pub def toString(ts: Timestamp64[e,t]): String = 
		let (y,m,d,h,mm,s,ss,offset,zone) = Timestamp64.toItems(ts);
		String.padLeft(4,'0',"${y}")+"-"+
		String.padLeft(2,'0',"${m}")+"-"+
		String.padLeft(2,'0',"${d}")+"T"+
		String.padLeft(2,'0',"${h}")+":"+
		String.padLeft(2,'0',"${mm}")+":"+
		String.padLeft(2,'0',"${s}")+
		".${Timestamp64.Tick.fractionalToString((Timestamp64.Tick.mk(Int32.toInt64(ss)):t))}${Timestamp64.offsetToString(offset)}"+
		"[${zone}]"
}

instance FromString[Timestamp64[e,t]] with Timestamp64.Epoch[e], Timestamp64.Tick[t] {
	pub def fromString(str: String): Option[Timestamp64[e,t]] =  
		use Timestamp64.Epoch;
		use Timestamp64.fromItems;
		use Timestamp64.Tick;
		
		match String.splitOn(substr="T",str) {
			case date::Nil => match Timestamp64.Date.fromString(date) {case Ok((y,m,d)) => Some(fromItems((y,m,d,0,0,0,0,0,Timestamp64.Zone.UTC))) case _ => None}
			case ""::time::Nil => match Timestamp64.Time.fromStringSub(time,Tick.fractionalString((Tick.mk(0i64):t))) {case Ok((h,m,s,ss,o,z)) => Some(fromItems(((Epoch.firstYear((Epoch.mk():e))),1,1,h,m,s,ss,o,z))) case _ => None}
			case date::time::Nil => match (Timestamp64.Date.fromString(date),Timestamp64.Time.fromStringSub(time,Tick.fractionalString((Tick.mk(0i64):t)))) {
				case (Ok((y,m,d)), Ok((h,mm,s,ss,o,z))) => Some(fromItems((y,m,d,h,mm,s,ss,o,z)))
				case _ => None
			} 
			case _ => None
		}
}


instance Eq[Timestamp64[e,t]] with Timestamp64.Epoch[e], Timestamp64.Tick[t] {
	pub def eq(a:Timestamp64[e,t], b:Timestamp64[e,t]): Bool =
		let Timestamp64.Timestamp64(_,ta,_) = a;
		let Timestamp64.Timestamp64(_,tb,_) = b;
		Timestamp64.Tick.count(ta) == Timestamp64.Tick.count(tb)
}

instance Add[Timestamp64[e,t]] with Timestamp64.Epoch[e], Timestamp64.Tick[t] {
	pub def add(a:Timestamp64[e,t], b:Timestamp64[e,t]):Timestamp64[e,t]  = Timestamp64.add(a,b)
}

instance Sub[Timestamp64[e,t]] with Timestamp64.Epoch[e], Timestamp64.Tick[t] {
	pub def sub(a:Timestamp64[e,t], b:Timestamp64[e,t]):Timestamp64[e,t]  = Timestamp64.subtract(a,b)
}

mod Timestamp64 {
	use Error.Error
	use Timestamp64.Zone
	use Timestamp64.Tick

	pub enum LocalTime(Int32,Int32,Int32,Int32,Int32,Int32,Int32)

	///
	/// The components of a date-time are in Utc
	/// Utc(year,month,day,hour,minute,second,subsecond)
	/// 
	pub enum Utc(Int32,Int32,Int32,Int32,Int32,Int32,Int32)
			
	pub def now(): Result[Error,Timestamp64[Epoch.Unix,Tick.MilliSecond]] \ IO = 
	    run {
			forM(
				zone <- Zone.systemTimezone()
			) yield fromInt64(Clock.now(),zone)
	    } with Clock.runWithIO

	pub def offsetToString(offset: Int32): String =
		let hours = Int32.abs(offset / 3600);
		let hourss = "${hours}";
		let seconds = "${Int32.abs(offset - hours*3600)}";   
		"${if(offset >= 0) "+" else "-"}${String.padLeft(2,'0',hourss)}:${String.padLeft(2,'0',seconds)}"
	
	pub def fromItems(args:(Int32,Int32,Int32,Int32,Int32,Int32,Int32,Int32,Zone)): Timestamp64[e,t] with Epoch[e], Tick[t] =
		let (y,m,d,h,mm,s,rt,o,z) = args; 
		let days = Epoch.daysFrom((Epoch.mk():e),(y,m,d));
		let seconds = days*(24i64*3600i64);
		let dayTicks = Tick.fromSeconds((Tick.mk(0i64):t),seconds);
		let clockTicks = Tick.fromSeconds((Tick.mk(0i64):t),Int32.toInt64(h*3600+mm*60+s));
		let offsetTicks = Tick.fromSeconds((Tick.mk(0i64):t),Int32.toInt64(o));
		let ticks = dayTicks + clockTicks + Int32.toInt64(rt) - offsetTicks;
		Timestamp64.Timestamp64((Epoch.mk():e),(Tick.mk(ticks):t),z)
	
	pub def toItemsWithOffset(ts: Timestamp64[e,t], offset: Int32): (Int32,Int32,Int32,Int32,Int32,Int32,Int32,Int32,Zone) with Epoch[e], Tick[t] =
		let Timestamp64.Timestamp64(epoch,tick,zone) = ts;
		let ticks = Tick.count(tick);
		let offsetTicks = Tick.fromSeconds((Tick.mk(0i64):t),Int32.toInt64(offset));
		let dayTicks = Tick.fromSeconds(tick,24i64*3600i64);
		let days = (ticks + offsetTicks) / dayTicks;
		let hoursR = (ticks + offsetTicks - days*dayTicks);
		let hours = hoursR / Tick.fromSeconds(tick,3600i64);
		let minutesR = hoursR - hours*Tick.fromSeconds(tick,3600i64);
		let minutes = minutesR / Tick.fromSeconds(tick,60i64);
		let secondsR = minutesR - minutes*Tick.fromSeconds(tick,60i64);
		let seconds = secondsR / Tick.fromSeconds(tick,1i64);
		let ss64 = secondsR - seconds*Tick.fromSeconds(tick,1i64);
		let ss = match Int64.tryToInt32(ss64) {case Some(x) => x case _ => 0};
		let (y,m,d) = Epoch.toDate(epoch,days);
        let h = match Int64.tryToInt32(hours) {case Some(x) => x case _ => 0};
        let mm = match Int64.tryToInt32(minutes) {case Some(x) => x case _ => 0};
        let s = match Int64.tryToInt32(seconds) {case Some(x) => x case _ => 0};
		(y,m,d,h,mm,s,ss,offset,zone)

	pub def toItems(ts: Timestamp64[e,t]): (Int32,Int32,Int32,Int32,Int32,Int32,Int32,Int32,Zone) with Epoch[e], Tick[t] =
		let (y,m,d,h,mm,s,ss,_,zone) = toItemsWithOffset(ts,0);
		let ss64 = Int32.toInt64(ss);		
		let ss_ns = match Int64.tryToInt32(Tick.count((Tick.convert((Tick.mk(ss64):t)):Tick.NanoSecond))) {case Some(x) => x case _ => 0};
		match Zone.offsetFromUtc(Utc.Utc(y,m,d,h,mm,s,ss_ns),zone) {
			case Ok(offset) => toItemsWithOffset(ts,offset)
			case _ => toItemsWithOffset(ts,0)
		}

	pub def toTimeItems(ts: Timestamp64[e,t]): (Int32,Int32,Int32,Int32) with Epoch[e], Tick[t] = 
		let (_,_,_,h,mm,s,ss,_,_) = toItems(ts);
		(h,mm,s,ss)

	pub def fromTimeItems(args: (Int32,Int32,Int32,Int32)): Timestamp64[e,t]  with Epoch[e], Tick[t] = 
		let (h,mm,s,ss) = args;
		fromItems((1,1,1,h,mm,s,ss,0,Zone.UTC))

	pub def toDateItems(ts: Timestamp64[e,t]): (Int32,Int32,Int32) with Epoch[e], Tick[t] = 
		let (y,m,d,_,_,_,_,_,_) = toItems(ts);
		(y,m,d)

	pub def itemsFromDateItems(args: (Int32,Int32,Int32)): Timestamp64[e,t]  with Epoch[e], Tick[t] = 
		let (y,m,d) = args;
		fromItems((y,m,d,0,0,0,0,0,Zone.UTC))

	pub def toInt64(ts: Timestamp64[e,t]): Int64 with Epoch[e], Tick[t] = let Timestamp64.Timestamp64(_,tick,_) = ts;
		Tick.count(tick)

	pub def fromInt64(ts: Int64, z: Zone ):Timestamp64[e,t] with Epoch[e], Tick[t] = Timestamp64.Timestamp64((Epoch.mk():e),(Tick.mk(ts):t),z)

	pub def convertTick(ts: Timestamp64[e,t]): Timestamp64[e,t2] with Epoch[e], Tick[t], Tick[t2] =
		let Timestamp64.Timestamp64(epoch,tick,zone) = ts;
		let (n,d) = Tick.frequency(tick);
		let (n1,d1) = Tick.frequency((Tick.mk(0i64):t2));
		let ticks = Tick.count(tick);
		let ticks1 = (ticks * n1 * d) / (n * d1);
		Timestamp64.Timestamp64(epoch,(Tick.mk(ticks1):t2),zone)

	pub def subtract(a: Timestamp64[e,t], b: Timestamp64[e,t]): Timestamp64[e,t] with Epoch[e], Tick[t] =
		let Timestamp64.Timestamp64(epocha,ticka,zonea) = a;
		let Timestamp64.Timestamp64(_,tickb,_) = b;
		Timestamp64.Timestamp64(epocha,(Tick.mk(Tick.count(ticka) - Tick.count(tickb)):t),zonea)

	pub def add(a: Timestamp64[e,t], b: Timestamp64[e,t]): Timestamp64[e,t] with Epoch[e], Tick[t] =
		let Timestamp64.Timestamp64(epocha,ticka,zonea) = a;
		let Timestamp64.Timestamp64(_,tickb,_) = b;
		Timestamp64.Timestamp64(epocha,(Tick.mk(Tick.count(ticka) + Tick.count(tickb)):t),zonea)

	pub def ymd(v : Vector[String]):Vector[(String,String,String)]  = {
	    let months = #{
	        Month("1","jan").
	        Month("1","january").
	        Month("2","feb").
	        Month("2","february").
	        Month("3","mar").
	        Month("3","march").
	        Month("4","apr").
	        Month("4","april").
	        Month("5","may").
	        Month("6","jun").
	        Month("6","june").
	        Month("7","jul").
	        Month("7","july").
	        Month("8","aug").
	        Month("8","august").
	        Month("9","sep").
	        Month("9","september").
	        Month("10","oct").
	        Month("10","october").
	        Month("11","nov").
	        Month("11","november").
	        Month("12","dec").
	        Month("12","december").
	        Month(p,p) :- let p = Vector.map(Int32.toString,Vector.range(1, 13)).
	        Month(o,p) :- let (o,p) = Vector.map(x -> (Int32.toString(x),"0"+Int32.toString(x)),Vector.range(1, 10)).
	    };
	    let days = #{
	      Day(p) :- let p = Vector.map(Int32.toString,Vector.range(1, 32)).
	      Day(p) :- let p = Vector.map(x -> "0"+Int32.toString(x),Vector.range(1, 10)).
	    };

	    let dates = #{
	        Date(y,n,m,d) :- Final(m,d,y),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Date(y,n,m,d) :- Final(m,y,d),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Date(y,n,m,d) :- Final(y,m,d),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Date(y,n,m,d) :- Final(d,m,y),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Date(y,n,m,d) :- Final(y,d,m),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Date(y,n,m,d) :- Final(d,y,m),Month(n,m), Day(d), if(match Int32.fromString(y){case Some(_)=>true case _ => false}).
	        Final(Vector.get(0,v) |> String.toLowerCase,Vector.get(1,v) |> String.toLowerCase,Vector.get(2,v) |> String.toLowerCase).
	    };
	    query months,days,dates select (y,n,d) from Date(y,n,m,d)
	}

    pub def convertYMD(s:String): String =
            use String.padLeft;
            let p2 = padLeft(2,'0');
            let p4 = padLeft(4,'0');
            let group = Regex.capture(regex"\\w+(\\W)\\w+(\\W)\\w+",s);
            match group {
                    case d::d2::Nil if d == d2 => let r = String.splitOn(substr=d,s) |> List.toVector |> ymd; 
                            if (r |> Vector.length > 0){let(y,m,dd) = Vector.get(0,r); "${p4(y)}-${p2(m)}-${p2(dd)}"} else {s}
                    case _ => s
            }
}


