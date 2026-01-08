mod Timestamp64 {
	
	pub trait Tick[t] {
		pub def frequency(_: t): (Int64,Int64)
		pub def mk(v:Int64): t
		pub def count(c:t): Int64
		pub def fractionalString(_: t, s: String): String
		pub def fractionalToString(x: t): String 
	}

	mod Tick {
		use Timestamp64.Tick
		
		pub enum Day(Int64)
		pub enum Second(Int64)
		pub enum MilliSecond(Int64)
		pub enum NanoSecond(Int64)

 		instance Tick[Day] {
			pub def frequency(_: Day): (Int64,Int64) = (1i64,86400i64)   
			pub def mk(v:Int64): Day = Day.Day(v)
			pub def count(c:Day): Int64 = let Day.Day(x) = c; x
			pub def fractionalString(_: Day, _: String): String = "0"
			pub def fractionalToString(_: Day): String = "" 
		}

 		instance Tick[Second] {
			pub def frequency(_: Second): (Int64,Int64) = (1i64,1i64)   
			pub def mk(v:Int64): Second = Second.Second(v)
			pub def count(c:Second): Int64 = let Second.Second(x) = c; x
			pub def fractionalString(_: Second, _: String): String = "0"
			pub def fractionalToString(_: Second): String = "" 
		}

		instance Tick[MilliSecond] {
			pub def frequency(_: MilliSecond): (Int64,Int64) = (1000i64,1i64)   
			pub def mk(v:Int64): MilliSecond = MilliSecond.MilliSecond(v)
			pub def count(c:MilliSecond): Int64 = let MilliSecond.MilliSecond(x) = c; x
			pub def fractionalString(_: MilliSecond, s: String): String = fractional(3,s) 
			pub def fractionalToString(t: MilliSecond): String = fractionalTo(3,Tick.count(t)) 
		}

 		instance Tick[NanoSecond] {
			pub def frequency(_: NanoSecond): (Int64,Int64) = (1000000000i64,1i64)   
			pub def mk(v:Int64): NanoSecond = NanoSecond.NanoSecond(v)
			pub def count(c:NanoSecond): Int64 = let NanoSecond.NanoSecond(x) = c; x
			pub def fractionalString(_: NanoSecond, s: String): String = fractional(9,s) 
			pub def fractionalToString(t: NanoSecond): String = fractionalTo(9,Tick.count(t)) 
		}

		pub def fromSeconds(tick:u,seconds:Int64):Int64 with Tick[u] =
			let (n,d) = Tick.frequency(tick);
			seconds * n / d

		pub def convert(tick: t): t2 with Tick[t], Tick[t2] =
			let (n,d) = Tick.frequency(tick);
			let (n1,d1) = Tick.frequency((Tick.mk(0i64):t2));
			let ticks = Tick.count(tick);
			let ticks1 = (ticks * n1 * d) / (n * d1);
			(Tick.mk(ticks1):t2)

		def fractional(width: Int32, s: String): String = String.sliceLeft(end = width,String.padRight(width,'0',s))

		def fractionalTo(width: Int32, c: Int64): String =

			let v = ToString.toString(c);
			String.dropWhileRight(x -> '0' == x, String.padLeft(width-String.length(v)-1,'0',v))
	}
}
