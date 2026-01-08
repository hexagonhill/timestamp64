use Error.Error
use Timestamp64.Zone

@Test
def test05(): Unit \ Assert = Assert.assertEq(expected = Ok((11,0,0,0,0,Zone.UTC)),Timestamp64.Time.fromString("11"))

@Test
def hourInt32Overflow(): Unit \ Assert = Assert.assertEq(expected = Err(Error.HourParse("9999999999")),Timestamp64.Time.fromString("999999999999"))

@Test
def testMinute(): Unit \ Assert = Assert.assertEq(expected = Ok((0,60,0,0,0,Zone.UTC)),Timestamp64.Time.fromString("0:60"))

@Test
def minuteInt32Overflow(): Unit \ Assert = Assert.assertEq(expected = Err(Error.MinuteParse("9999999999")),Timestamp64.Time.fromString("1:999999999999"))

@Test
def testSecond(): Unit \ Assert = Assert.assertEq(expected = Ok((0,0,333,0,0,Zone.UTC)),Timestamp64.Time.fromString("0:0:333"))

@Test
def secondInt32Overflow(): Unit \ Assert = Assert.assertEq(expected = Err(Error.SecondParse("9999999999")),Timestamp64.Time.fromString("1:0:999999999999"))

@Test
def testSubSecond(): Unit \ Assert = Assert.assertEq(expected = Ok((0,0,0,1,0,Zone.UTC)),Timestamp64.Time.fromString("0:0:0.1"))

@Test
def subSecondInt32Overflow(): Unit \ Assert = Assert.assertEq(expected = Err(Error.SubSecondParse("9999999999")),Timestamp64.Time.fromString("0:0:0.999999999999Z"))

@Test
def zulu(): Unit \ Assert = Assert.assertEq(expected = Ok((1111111111,1111111111,1111111111,1111111111,0,Zone.UTC)),Timestamp64.Time.fromString("1111111111:1111111111:1111111111.1111111111Z"))

@Test
def zulu2(): Unit \ Assert = Assert.assertEq(expected = Ok((1111111111,1111111111,1111111111,0,0,Zone.UTC)),Timestamp64.Time.fromString("1111111111:1111111111:1111111111Z"))

@Test
def zulu3(): Unit \ Assert = Assert.assertEq(expected = Ok((1111111111,1111111111,0,0,0,Zone.UTC)),Timestamp64.Time.fromString("1111111111:1111111111Z"))

@Test
def zulu4(): Unit \ Assert = Assert.assertEq(expected = Ok((1111111111,0,0,0,0,Zone.UTC)),Timestamp64.Time.fromString("1111111111Z"))

@Test
def offset(): Unit \ Assert = Assert.assertEq(expected = Ok((1111111111,1111111111,1111111111,1111111111,39600,Zone.Australia__Melbourne)),Timestamp64.Time.fromString("1111111111:1111111111:1111111111.1111111111+11:00[Australia/Melbourne]"))

@Test
def offset1(): Unit \ Assert = Assert.assertEq(expected = Err(Error.OffsetHourParse("-13")),Timestamp64.Time.fromString("0:0:0.0-13:70[Australia/Melbourne]"))

@Test
def offset2(): Unit \ Assert = Assert.assertEq(expected = Err(Error.OffsetMinuteParse("70")),Timestamp64.Time.fromString("0:0:0.0-12:70[Australia/Melbourne]"))
