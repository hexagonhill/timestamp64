use Error.Error

@Test
def monthValidation(): Unit \ Assert = Assert.assertEq(expected = Err(Error.DateInvalid((0,2,30))), Timestamp64.Date.validate2((0,2,30)))

@Test
def fromString01(): Unit \ Assert = Assert.assertEq(expected = Ok((2005,1,1)), Timestamp64.Date.fromString("2005"))

@Test
def fromString02(): Unit \ Assert = Assert.assertEq(expected = Ok((1,1,1)), Timestamp64.Date.fromString("0001"))

@Test
def fromDays01(): Unit \ Assert = Assert.assertEq(expected = (0,3,1), Timestamp64.Date.fromDays(0i64,0i64,0i64))

@Test
def fromDays02(): Unit \ Assert = Assert.assertEq(expected = (0,3,1), Timestamp64.Date.fromDays(0i64,0i64,-1i64))

@Test
def fromDays03(): Unit \ Assert = Assert.assertEq(expected = (0,3,1), Timestamp64.Date.fromDays(0i64,0i64,-1i64))

@Test
def fromDays04(): Unit \ Assert = Assert.assertEq(expected = (1970,1,1), Timestamp64.Date.fromDays(-1468000i64,536895458i64,0i64))
