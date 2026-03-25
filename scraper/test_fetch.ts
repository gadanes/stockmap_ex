async function test() {
  const headers = { 
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
    'Accept': 'application/json'
  };

  const emitenRes = await fetch("https://www.idx.co.id/primary/Helper/GetEmiten?emitenType=s", { headers });
  const emitenData = await emitenRes.json();
  
  // take first ticker
  const firstTickerArray = emitenData.data ? emitenData.data : (Array.isArray(emitenData) ? emitenData : emitenData.Items);
  const firstTicker = firstTickerArray?.[0];
  const kode = firstTicker?.KodeEmiten || "BBCA";

  console.log("Ticker Sample:", firstTicker);

  const profileRes = await fetch(`https://www.idx.co.id/primary/ListedCompany/GetCompanyProfilesDetail?KodeEmiten=${kode}&language=en-us`, { headers });
  const profileData = await profileRes.json();

  console.log("Profile Sample for", kode, JSON.stringify(profileData.PemegangSaham, null, 2));
}

test().catch(console.error);
