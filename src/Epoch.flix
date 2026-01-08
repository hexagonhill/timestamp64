mod Timestamp64 {
	
	pub trait Epoch[epoch] {
		pub def daysFrom(e: epoch, ymd: (Int32,Int32,Int32)): Int64
		pub def toDate(e: epoch, days: Int64 ): (Int32,Int32,Int32)
		pub def mk(): epoch
		pub def firstYear(_: epoch): Int32
	}

	mod Epoch {
		use Error.Error
		
		pub enum Zero{case Zero}
		pub enum Unix{case Unix}

		instance Timestamp64.Epoch[Zero] {
			pub def daysFrom(_: Zero, ymd: (Int32,Int32,Int32)): Int64 = Timestamp64.Date.toDays(0i64,0i64,ymd)
			pub def toDate(_: Zero, days: Int64): (Int32,Int32,Int32) = Timestamp64.Date.fromDays(0i64,0i64,days)
			pub def mk():Zero = Zero.Zero
			pub def firstYear(_: Zero): Int32 = 0
		}

		instance Timestamp64.Epoch[Unix] {
			pub def daysFrom(_: Unix, ymd: (Int32,Int32,Int32)): Int64 = Timestamp64.Date.toDays(-1468000i64,536895458i64,ymd)
			pub def toDate(_: Unix, days: Int64): (Int32,Int32,Int32) = Timestamp64.Date.fromDays(-1468000i64,536895458i64,days)
			pub def mk(): Unix = Unix.Unix
			pub def firstYear(_: Unix): Int32 = 1970
		}

	}
}
