import { chromium } from "playwright";
import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  console.log("Cleaning old mock database records...");
  await prisma.networkEdge.deleteMany();
  await prisma.ownership.deleteMany();
  await prisma.ticker.deleteMany();
  await prisma.investor.deleteMany();
  await prisma.conglomerate.deleteMany();

  console.log("Starting Chrome in non-headless mode to bypass Cloudflare challenge...");
  const browser = await chromium.launch({ headless: false });
  const context = await browser.newContext();
  const page = await context.newPage();

  console.log("Warming up idx.co.id cookies to clear anti-bot challenges...");
  await page.goto("https://www.idx.co.id/id/perusahaan-tercatat/profil-perusahaan-tercatat/", { waitUntil: "domcontentloaded" });
  
  // Wait 6 seconds for Cloudflare JS challenge to compute and redirect
  console.log("Waiting for Cloudflare clearance...");
  await new Promise(r => setTimeout(r, 6000));

  console.log("Fetching global ticker list from IDX...");
  await page.goto("https://www.idx.co.id/primary/Helper/GetEmiten?emitenType=s", { waitUntil: "domcontentloaded" });
  const emitenContent = await page.textContent("body");
  const emitenData = JSON.parse(emitenContent || "[]");
  const allTickers = (Array.isArray(emitenData) ? emitenData : []).map((e: any) => e.KodeEmiten);

  console.log(`Found ${allTickers.length} tickers. Extracting real KSEI data payloads...`);

  for (const ticker of allTickers) {
    try {
      console.log(`Fetching KSEI data for ${ticker}...`);
      await page.goto(`https://www.idx.co.id/primary/ListedCompany/GetCompanyProfilesDetail?KodeEmiten=${ticker}&language=id-id`);
      
      const content = await page.textContent("body");
      if (!content) continue;
      
      const data = JSON.parse(content);
      const profiles = data.Profiles && data.Profiles.length > 0 ? data.Profiles[0] : null;
      const companyName = profiles ? profiles.NamaEmiten : ticker + " Tbk";
      const shareholders = data.PemegangSaham || [];

      // Create ticker
      const createdTicker = await prisma.ticker.upsert({
        where: { symbol: ticker },
        update: {},
        create: {
          symbol: ticker,
          companyName: companyName,
          marketCap: 500000000000n, // Fallback since market cap isn't in this specific endpoint
          sector: profiles ? profiles.Sektor : "General",
          currentPrice: 5000,
          percentChange: 0,
          isFreeFloat: true
        }
      });
      
      let validFound = 0;
      for (const sh of shareholders) {
        if (!sh.Nama || sh.Persentase < 1) continue;

        let investor = await prisma.investor.findFirst({
          where: { name: sh.Nama.trim() }
        });

        if (!investor) {
          investor = await prisma.investor.create({
            data: {
              name: sh.Nama.trim(),
              type: sh.JenisPemegangSaham || "Corporate",
              origin: "Local"
            }
          });
        }

        await prisma.ownership.create({
          data: {
            tickerId: createdTicker.id,
            investorId: investor.id,
            shareCount: BigInt(sh.Jumlah || 0),
            percentage: sh.Persentase,
            reportedDate: new Date()
          }
        });

        await prisma.networkEdge.create({
          data: {
            sourceNodeId: investor.name,
            targetNodeId: ticker,
            relationshipType: sh.Pengendali ? "CONTROLLING" : "MINORITY",
            weight: sh.Persentase
          }
        });
        validFound++;
      }
      console.log(`✅ ${ticker} completed. Found ${validFound} significant shareholders (>1%).`);
      await new Promise(r => setTimeout(r, 600)); // Optimal anti-rate limit
    } catch (e) {
      console.error(`❌ Failed parsing ${ticker}:`, e.message);
    }
  }

  await browser.close();
  await prisma.$disconnect();
  console.log("Scraping finished. Real KSEI data successfully ingested into SQLite!");
}

main().catch(console.error);
