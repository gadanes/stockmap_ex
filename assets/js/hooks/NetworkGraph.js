import * as echarts from 'echarts';

export const NetworkGraph = {
  mounted() {
    this.chart = echarts.init(this.el);
    this.handleUpdate(this.el.dataset.graph);
    window.addEventListener('resize', () => this.chart.resize());
    
    this.handleEvent("update_graph", (payload) => {
      this.handleUpdate(payload.graph);
    });
  },

  updated() {
    // Usually dataset changes trigger this, but we rely on push_event for smooth transitions
  },

  handleUpdate(dataStr) {
    if (!dataStr) return;
    
    const { nodes, links } = JSON.parse(dataStr);

    const formattedNodes = nodes.map(n => ({
      name: n.id,
      symbolSize: n.radius > 20 ? n.radius : Math.max(8, n.radius * 2),
      itemStyle: {
        color: n.group === 'center' ? '#f97316' : '#3b82f6',
        borderColor: 'rgba(255,255,255,0.3)',
        borderWidth: n.group === 'center' ? 2 : 1,
        shadowColor: n.group === 'center' ? 'rgba(249,115,22,0.5)' : 'rgba(59,130,246,0.3)',
        shadowBlur: n.group === 'center' ? 12 : 4
      },
      label: {
        show: n.group === 'center',
        position: 'right',
        fontSize: 11,
        fontWeight: 'bold',
        color: '#f1f5f9',
        textShadowBlur: 4,
        textShadowColor: 'rgba(0,0,0,0.8)'
      }
    }));

    const formattedLinks = links.map(l => ({
      source: l.source,
      target: l.target,
      lineStyle: { 
         width: Math.max(1, Math.sqrt(l.value || 0)),
         color: 'rgba(148,163,184,0.25)'
      }
    }));

    const option = {
      backgroundColor: 'transparent',
      tooltip: {
        backgroundColor: 'rgba(15,23,42,0.95)',
        borderColor: 'rgba(255,255,255,0.1)',
        borderWidth: 1,
        textStyle: { color: '#f1f5f9', fontSize: 13 },
        formatter: function(params) {
          if (params.dataType === 'node') {
             return `<span style="font-weight:bold;">${params.data.name}</span>`;
          } else if (params.dataType === 'edge') {
             return `<span style="color:#94a3b8;">Ownership:</span> <b>${(params.data.lineStyle.width * params.data.lineStyle.width).toFixed(2)}%</b>`;
          }
        }
      },
      series: [
        {
          type: 'graph',
          layout: 'force',
          data: formattedNodes,
          links: formattedLinks,
          roam: true,
          force: {
            repulsion: 350,
            edgeLength: 140,
            gravity: 0.08
          },
          lineStyle: {
            color: 'rgba(148,163,184,0.25)',
            curveness: 0.1,
            opacity: 0.8
          },
          emphasis: {
            label: { show: true, color: '#ffffff', fontWeight: 'bold' },
            itemStyle: { shadowBlur: 20 }
          }
        }
      ]
    };

    this.chart.setOption(option, true);
  }
};
