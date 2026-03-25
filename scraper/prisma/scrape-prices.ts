import { PrismaClient } from '@prisma/client';
import YahooFinance from 'yahoo-finance2';

const yahooFinance = new YahooFinance();

const prisma = new PrismaClient();

// Add a simple delay to prevent overwhelming Yahoo's rate limits
const delay = (ms: number) => new Promise(res => setTimeout(res, ms));

async function main() {
  console.log('Fetching all tickers from database...');
  const tickers = await prisma.ticker.findMany({ select: { symbol: true } });
  console.log(`Found ${tickers.length} tickers to update.`);

  let updatedCount = 0;
  let errorCount = 0;

  for (const t of tickers) {
    const symbolWithSuffix = `${t.symbol}.JK`;
    try {
      // Fetch quote from Yahoo Finance
      const quote = (await yahooFinance.quote(symbolWithSuffix)) as any;

      if (quote) {
        const marketCap = quote.marketCap ? BigInt(Math.floor(quote.marketCap)) : undefined;
        const percentChange = quote.regularMarketChangePercent || 0;
        const currentPrice = quote.regularMarketPrice || 0;

        if (marketCap !== undefined) {
          // Update DB record
          await prisma.ticker.update({
            where: { symbol: t.symbol },
            data: {
              marketCap: marketCap,
              percentChange: percentChange,
              currentPrice: currentPrice,
            }
          });
          
          updatedCount++;
          console.log(`[${updatedCount}/${tickers.length}] ✅ Updated ${t.symbol} | Cap: ${marketCap} | Change: ${percentChange.toFixed(2)}%`);
        } else {
          console.log(`[WARN] ⚠️ ${t.symbol} missing market cap on Yahoo Finance.`);
        }
      } else {
        console.log(`[WARN] ⚠️ ${t.symbol} quote returned null.`);
      }
    } catch (e: any) {
      errorCount++;
      console.log(`[ERROR] ❌ Failed to fetch ${t.symbol}: ${e.message}`);
    }

    // Rate limit buffer: Wait gently between requests
    await delay(300);
  }

  console.log(`\n\n=== SCRAPE COMPLETE ===`);
  console.log(`Updated successfully: ${updatedCount}`);
  console.log(`Failed to fetch: ${errorCount}`);
}

main()
  .catch(e => {
    console.error('Fatal Scrape Error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
