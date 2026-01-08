use Timestamp64.Zone
use Timestamp64.Epoch
use Timestamp64.Tick

import java.time.ZoneId
import java.time.LocalDateTime
import java.time.ZonedDateTime

@Test
def timestamp6401(): Unit \ Assert =
	let ans = Timestamp64.Timestamp64(Epoch.Unix.Unix,Tick.NanoSecond.NanoSecond(1762819871100000000i64),Zone.Australia__Melbourne);
	let val:Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.1+11:00[Australia/Melbourne]");
	Assert.assertEq(expected = Some(ans),val)

@Test
def timestamp6402(): Unit \ Assert =
	let zone = unsafe IO {ZoneId.of("Australia/Melbourne")};
	let zd = unsafe IO {ZonedDateTime.of(2025,11,11, 11,11,11,100000000,zone).toInstant().toEpochMilli()};
    let t:Timestamp64[Epoch.Unix,Tick.MilliSecond] = Timestamp64.fromItems((2025,11,11,11,11,11,100,39600,Zone.Australia__Melbourne));
    let i = Timestamp64.toInt64(t);
	Assert.assertEq(expected = zd,i)

@Test
def timestamp6403(): Unit \ Assert =
    let t:Timestamp64[Epoch.Unix,Tick.NanoSecond] = Timestamp64.fromItems((2025,11,11,11,11,11,100000000,39600,Zone.Australia__Melbourne));
	let val:Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.1+11:00[Australia/Melbourne]");
	Assert.assertEq(expected = Some(t),val)

@Test
def timestamp6404(): Unit \ Assert =
	let v :Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.3+11:00[Australia/Melbourne]");
	let s = match v {
		case Some(s) => ToString.toString(s)
		case None => ""
	};
	Assert.assertEq(expected = "2025-11-11T11:11:11.3+11:00[Australia/Melbourne]",s)

@Test
def timestamp64Add00(): Unit \ Assert =
	let a : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.3+11:00[Australia/Melbourne]");
	let ans : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:12.3+11:00[Australia/Melbourne]");
	let b : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("T0:0:1");
	let r = forM(aa <- a; bb <- b) yield aa + bb;
	Assert.assertEq(expected = ans,r)

@Test
def timestamp64Add01(): Unit \ Assert =
	let a : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.3+11:00[Australia/Melbourne]");
	let ans : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.301+11:00[Australia/Melbourne]");
	let b : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("T0:0:0.001");
	let r = forM(aa <- a; bb <- b) yield aa + bb;
	Assert.assertEq(expected = ans,r)

@Test
def timestamp64Sub00(): Unit \ Assert =
	let a : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:11.3+11:00[Australia/Melbourne]");
	let ans : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("2025-11-11T11:11:10.3+11:00[Australia/Melbourne]");
	let b : Option[Timestamp64[Epoch.Unix,Tick.NanoSecond]] = FromString.fromString("T0:0:1");
	let r = forM(aa <- a; bb <- b) yield aa - bb;
	Assert.assertEq(expected = ans,r)

@Test
def ymd00(): Unit \ Assert =
	let a = "Feb 1 2000";
	let b = Timestamp64.convertYMD(a);
	Assert.assertEq(expected = "2000-02-01",b)

@Test
def ymd01(): Unit \ Assert =
	let a = "feb 20 2";
	let b = Timestamp64.convertYMD(a);
	Assert.assertEq(expected = "0002-02-20",b)

@Test
def ymd02(): Unit \ Assert =
	let a = "1 2000 february";
	let b = Timestamp64.convertYMD(a);
	Assert.assertEq(expected = "2000-02-01",b)

@Test
def ymd03(): Unit \ Assert =
	let a = "february 2000 1";
	let b = Timestamp64.convertYMD(a);
	Assert.assertEq(expected = "2000-02-01",b)
