import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding Database...');

  // Cleanup
  await prisma.networkEdge.deleteMany();
  await prisma.ownership.deleteMany();
  await prisma.ticker.deleteMany();
  await prisma.investor.deleteMany();
  await prisma.conglomerate.deleteMany();

  // Create Tickers
  const tickers = await Promise.all([
    prisma.ticker.create({ data: { symbol: 'BBCA', companyName: 'Bank Central Asia Tbk', marketCap: 1100000000000n, sector: 'Financials', currentPrice: 9500, percentChange: 0.8, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'BBRI', companyName: 'Bank Rakyat Indonesia Tbk', marketCap: 800000000000n, sector: 'Financials', currentPrice: 5000, percentChange: -1.2, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'BMRI', companyName: 'Bank Mandiri Tbk', marketCap: 700000000000n, sector: 'Financials', currentPrice: 6500, percentChange: 2.1, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'TLKM', companyName: 'Telkom Indonesia Tbk', marketCap: 500000000000n, sector: 'Telecommunication', currentPrice: 3800, percentChange: -0.5, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'ASII', companyName: 'Astra International Tbk', marketCap: 250000000000n, sector: 'Industrials', currentPrice: 6000, percentChange: 1.5, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'UNTR', companyName: 'United Tractors Tbk', marketCap: 120000000000n, sector: 'Industrials', currentPrice: 24000, percentChange: 0.5, isFreeFloat: false } }),
    prisma.ticker.create({ data: { symbol: 'BSSR', companyName: 'Baramulti Suksessarana Tbk', marketCap: 20000000000n, sector: 'Energy', currentPrice: 4200, percentChange: -1.0, isFreeFloat: false } }),
    prisma.ticker.create({ data: { symbol: 'ADRO', companyName: 'Adaro Energy Tbk', marketCap: 80000000000n, sector: 'Energy', currentPrice: 2500, percentChange: 3.2, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'ITMG', companyName: 'Indo Tambangraya Tbk', marketCap: 30000000000n, sector: 'Energy', currentPrice: 28000, percentChange: -0.8, isFreeFloat: true } }),
    prisma.ticker.create({ data: { symbol: 'PTBA', companyName: 'Bukit Asam Tbk', marketCap: 45000000000n, sector: 'Energy', currentPrice: 2600, percentChange: 1.1, isFreeFloat: true } }),
  ]);

  // Create Investors
  const hHapsoro = await prisma.investor.create({ data: { name: 'Happy Hapsoro', type: 'Individual', origin: 'Local' } });
  
  // Create Ownershps (Happy Hapsoro holding energy/industrials)
  await prisma.ownership.create({ data: { tickerId: tickers.find(t => t.symbol === 'UNTR')!.id, investorId: hHapsoro.id, shareCount: 50000000n, percentage: 5.5, reportedDate: new Date() } });
  await prisma.ownership.create({ data: { tickerId: tickers.find(t => t.symbol === 'BSSR')!.id, investorId: hHapsoro.id, shareCount: 30000000n, percentage: 7.2, reportedDate: new Date() } });
  await prisma.ownership.create({ data: { tickerId: tickers.find(t => t.symbol === 'ADRO')!.id, investorId: hHapsoro.id, shareCount: 150000000n, percentage: 2.1, reportedDate: new Date() } });
  await prisma.ownership.create({ data: { tickerId: tickers.find(t => t.symbol === 'ITMG')!.id, investorId: hHapsoro.id, shareCount: 20000000n, percentage: 3.5, reportedDate: new Date() } });
  await prisma.ownership.create({ data: { tickerId: tickers.find(t => t.symbol === 'PTBA')!.id, investorId: hHapsoro.id, shareCount: 400000000n, percentage: 1.8, reportedDate: new Date() } });

  // Create NetworkEdges for D3
  const hHapsoroNodeId = "HAPPY HAPSORO";
  const edges = [
    { target: 'UNTR', weight: 5.5 },
    { target: 'BSSR', weight: 7.2 },
    { target: 'ADRO', weight: 2.1 },
    { target: 'ITMG', weight: 3.5 },
    { target: 'PTBA', weight: 1.8 },
  ];

  for (const edge of edges) {
    await prisma.networkEdge.create({
      data: {
        sourceNodeId: hHapsoroNodeId,
        targetNodeId: edge.target,
        relationshipType: 'OWNERSHIP',
        weight: edge.weight
      }
    });
  }

  console.log('Database seeded successfully.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
