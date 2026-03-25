# IndoCap Scraper

Node.js-based data scrapers that populate the SQLite database used by the IndoCap Phoenix app.

## Prerequisites

```bash
cd scraper/
npm install
npx playwright install chromium
```

## Scripts

| Command | What it does |
|---|---|
| `npm run scrape` | Full KSEI ownership scrape — fetches all ~959 tickers, shareholders, and builds NetworkEdges. Launches a visible Chrome window to bypass Cloudflare. |
| `npm run scrape-prices` | Updates market cap, price, and % change for all tickers using Yahoo Finance. No browser needed. |
| `npm run seed` | Seeds a minimal set of mock tickers and investors for local dev. |
| `npm run test-fetch` | Tests IDX API connectivity without writing to DB. |
| `npm run db:push` | Applies Prisma schema to the SQLite DB without running migrations. |
| `npm run db:studio` | Opens Prisma Studio to browse the DB visually. |

## Database

The SQLite database lives at `prisma/dev.db`. The Phoenix app (`stockmap_ex/`) reads from this same file.

**Typical workflow:**
1. Run `npm run scrape` — populates tickers, investors, ownerships, and network edges from KSEI
2. Run `npm run scrape-prices` — enriches tickers with live market cap from Yahoo Finance
3. The Phoenix server at `http://localhost:4000` automatically reflects the new data

## Notes

- The KSEI scraper uses Playwright with `headless: false` to bypass Cloudflare JS challenges — a browser window will open
- Rate limiting is built in (600ms between tickers for KSEI, 300ms for Yahoo Finance)
- Treasury stock and retail investor ("Masyarakat") entries are filtered in the Phoenix query layer, not here
