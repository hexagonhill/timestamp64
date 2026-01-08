use Error.Error
use Timestamp64.Zone

@Test
def testZoneOffest01(): Unit \ Assert = Assert.assertEq(expected = Ok(39600),Zone.offsetFromUtc(Timestamp64.Utc.Utc(2026,1,1,0,0,0,0),Zone.Australia__Melbourne))
 
@Test
def testZoneOffest02(): Unit \ Assert = Assert.assertEq(expected = Ok(36000),Zone.offsetFromUtc(Timestamp64.Utc.Utc(2026,4,5,2,30,0,0),Zone.Australia__Melbourne))
 
@Test
def testZoneOffest03(): Unit \ Assert = Assert.assertEq(expected = Ok(36000),Zone.offsetFromUtc(Timestamp64.Utc.Utc(2026,4,5,3,30,0,0),Zone.Australia__Melbourne))

@Test
def testZoneOffest04(): Unit \ Assert = Assert.assertEq(expected = Err(Error.JavaException("Invalid value for MonthOfYear (valid values 1 - 12): 14")),Zone.offsetFromUtc(Timestamp64.Utc.Utc(2026,14,5,3,30,0,0),Zone.Australia__Melbourne))
