import * as echarts from 'echarts';

export const MarketHeatmap = {
  mounted() {
    this.chart = echarts.init(this.el);
    this.handleUpdate();
    
    window.addEventListener('resize', () => {
      this.chart.resize();
    });
  },

  updated() {
    this.handleUpdate();
  },

  handleUpdate() {
    const dataStr = this.el.dataset.tickers;
    if (!dataStr) return;
    
    const tickers = JSON.parse(dataStr);
    
    // Group by sector for a nice treemap structure
    const sectors = {};
    tickers.forEach(t => {
      const sector = t.sector || 'General';
      if (!sectors[sector]) {
        sectors[sector] = { name: sector, value: 0, children: [] };
      }
      
      const val = parseFloat(t.size);
      sectors[sector].value += val;
      sectors[sector].children.push({
        name: t.name,
        value: val,
        percentChange: t.percentChange,
        companyName: t.companyName,
        currentPrice: t.currentPrice
        // ECharts styling mapped individually based on performance
      });
    });
    
    const colors = {
      strongGreen: '#059669',
      green: '#10b981',
      lightGreen: '#34d399',
      gray: '#9ca3af',
      lightRed: '#ef4444',
      red: '#dc2626',
      strongRed: '#991b1b',
    };

    const getColor = (percent) => {
      if (percent > 3) return colors.strongGreen;
      if (percent > 0.5) return colors.green;
      if (percent > -0.5) return colors.gray;
      if (percent > -3) return colors.red;
      return colors.strongRed;
    };

    // Inject styles
    Object.values(sectors).forEach(sec => {
        sec.children.forEach(child => {
            child.itemStyle = {
                color: getColor(child.percentChange),
                borderColor: '#ffffff',
                borderWidth: 1.5,
                gapWidth: 1
            };
        });
    });

    const rootData = Object.values(sectors);

    const option = {
      tooltip: {
        formatter: function (info) {
          const { name, value, treePathInfo } = info;
          if (treePathInfo.length === 2) {
             return `<div class="font-bold border-b pb-1 mb-1">${name} Sector</div>Total Market Cap: ${(value / 1e12).toFixed(2)} Trillion Rupiah`;
          }
          const { percentChange, companyName, currentPrice } = info.data;
          const sign = percentChange > 0 ? '+' : '';
          return `
            <div class="px-2 py-1">
              <div class="font-bold text-lg border-b pb-1 mb-1">${name} - ${companyName}</div>
              <div class="flex justify-between mt-2">
                 <span class="text-gray-500 mr-4">Price:</span> 
                 <span class="font-bold">Rp ${currentPrice.toLocaleString()}</span>
              </div>
              <div class="flex justify-between">
                 <span class="text-gray-500 mr-4">Movement:</span> 
                 <span class="font-bold ${percentChange >= 0 ? 'text-emerald-500' : 'text-red-500'}">${sign}${percentChange.toFixed(2)}%</span>
              </div>
              <div class="flex justify-between mt-1">
                 <span class="text-gray-500 mr-4">Mkt Cap:</span> 
                 <span class="font-bold">Rp ${(value / 1e12).toFixed(2)} T</span>
              </div>
            </div>
          `;
        }
      },
      series: [
        {
          name: 'IDX',
          type: 'treemap',
          roam: false,
          nodeClick: false,
          breadcrumb: { show: false },
          data: rootData,
          label: {
            show: true,
            formatter: function(info) {
               if(info.treePathInfo.length === 2) return info.name; // Sector level
               const { percentChange } = info.data;
               const sign = percentChange > 0 ? '+' : '';
               return `{name|${info.name}}\n{change|${sign}${percentChange.toFixed(2)}%}`;
            },
            rich: {
              name: { fontSize: 13, fontWeight: 'bold', color: '#fff', align: 'center', lineHeight: 20 },
              change: { fontSize: 10, color: 'rgba(255,255,255,0.9)', align: 'center' }
            }
          },
          levels: [
            {
              itemStyle: { borderColor: '#fff', borderWidth: 0, gapWidth: 1 }
            },
            {
              itemStyle: { borderColor: '#fff', borderWidth: 2, gapWidth: 1 },
              upperLabel: { show: true, height: 25, color: '#333', fontWeight: 'bold' } // Sector labels
            },
            {
              itemStyle: { borderColor: '#fff', borderWidth: 1, gapWidth: 1 },
            }
          ]
        }
      ]
    };

    this.chart.setOption(option, true);
  }
};
