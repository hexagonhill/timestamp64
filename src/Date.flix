mod Timestamp64 {
	mod Date {
		use Error.Error
	
		pub def fromWithDefault(str: String, d: Int32): Option[Int32] = match str {case "" => Some(d) case _ => FromString.fromString(str)}

		pub def fromString(str: String): Result[Error,(Int32,Int32,Int32)] =
			let cap = Regex.capture(regex"(\\d{4,})(-(\\d{2})(-(\\d{2}))?)?",str);
			match cap {
				case y::_::m::_::d::Nil =>
					forM(
						year <- Option.toOk(Error.YearParse(y),(FromString.fromString(y):Option[Int32]));
						month <- Option.toOk(Error.MonthParse(m),Option.flatMap(x -> if(x >= 1 and x <= 12) Some(x) else None ,fromWithDefault(m,1)));
						day <- Option.toOk(Error.DayParse(d),Option.flatMap(x -> if(x >= 1 and x <= 31) Some(x) else None ,fromWithDefault(d,1)));
						items <- validate2((year,month,day))
					) yield items
				case _ => Err(Error.DateParse(str))
			}

		pub def validate2(ymd:(Int32,Int32,Int32)):Result[Error,(Int32,Int32,Int32)] =
			let days = toDays(0i64,0i64,ymd);
			let ymdCheck = fromDays(0i64,0i64,days);
			if(ymd == ymdCheck) Ok(ymd) else Err(Error.DateInvalid(ymd))

		// Derived from gnu stdc++ chrono code
	    // Proposition 6.2 of Neri and Schneider,
	    // "Euclidean Affine Functions and Applications to Calendar Algorithms".
	    // https://arxiv.org/abs/2102.06959
		// Authors code https://github.com/cassioneri/eaf
		pub def toDays(z2: Int64, r2_e3: Int64, ymd: (Int32,Int32,Int32)): Int64 =
			let (y32,m32,d32) = ymd;
			let y = Int32.toInt64(y32);
			let m = Int32.toInt64(m32);
			let d = Int32.toInt64(d32);

			let y1 = y - z2;
			let m1 = m;
			let d1 = d;

			let j  = m1 < 3i64;
			let y0 = y1 - if (j) 1i64 else 0i64;
			let m0 = if (j) m1 + 12i64 else m1;
			let d0 = d1 - 1i64;

			let q1 = y0 / 100i64;
			let yc = 1461i64 * y0 / 4i64 - q1 + q1 / 4i64;
			let mc = (979i64 * m0 - 2919i64) / 32i64;
			let dc = d0;

			yc + mc + dc - r2_e3

		// Derived from gnu stdc++ chrono code
	    // Proposition 6.3 of Neri and Schneider,
	    // "Euclidean Affine Functions and Applications to Calendar Algorithms".
	    // https://arxiv.org/abs/2102.06959
		// Authors code https://github.com/cassioneri/eaf
		pub def fromDays(z2: Int64, r2_e3: Int64, tp : Int64) : (Int32,Int32,Int32) =
			let r0 = tp + r2_e3;

			let n1 = 4i64 * r0 + 3i64;
			let q1 = n1 / 146097i64;
			let r1 = Int64.remainder(n1, 146097i64) / 4i64;

			let p32 = Int64.leftShift(1i64,32);
			let n2 = 4i64 * r1 + 3i64;
			let u2 = 2939745i64 * n2;
			let q2 = u2 / p32;
			let r2 = Int64.remainder(u2, p32) / 2939745i64 / 4i64;

			let p16 = Int64.leftShift(1i64, 16);
			let n3 = 2141i64 * r2 + 197913i64;
			let q3 = n3 / p16;
			let r3 = Int64.remainder(n3,p16) / 2141i64;

			let y0 = 100i64 * q1 + q2;
			let m0 = q3;
			let d0 = r3;

			let j = if (r2 >= 306i64) 1i64 else 0i64;
			let y1 = y0 + j;
			let m1 = if(j==1i64) m0 - 12i64 else m0;
			let d1 = d0 + 1i64;
			let y = match Int64.tryToInt32(y1+z2) {case Some(x) => x case _ => 0};
			let m = match Int64.tryToInt32(m1) {case Some(x) => x case _ => 1};
			let d = match Int64.tryToInt32(d1) {case Some(x) => x case _ => 1};
			(y,m,d)
	}
}
