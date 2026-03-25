defmodule StockmapExWeb.MarketLive do
  use StockmapExWeb, :live_view
  alias StockmapEx.Market

  def mount(_params, _session, socket) do
    if connected?(socket) do
      # In a real app we might subscribe to standard updates here
    end

    tickers = Market.list_tickers_for_heatmap()
              |> Enum.sort_by(& &1.size, :desc)
              |> Enum.take(200) # Heatmaps get too dense; capping initially

    {:ok,
     socket
     |> assign(:page_title, "Market Heatmap")
     |> assign(:tickers_json, Jason.encode!(tickers))}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-950 text-slate-50 font-sans selection:bg-blue-500/30 py-8">
      <div class="max-w-7xl mx-auto px-6 relative z-10">
        <div class="mb-8 flex flex-col md:flex-row md:justify-between md:items-end gap-6">
          <div>
            <div class="inline-flex items-center rounded-full border border-blue-500/30 bg-blue-500/10 px-3 py-1 text-[10px] font-bold text-blue-400 mb-3 tracking-widest uppercase">
              Live Heatmap
            </div>
            <h1 class="text-4xl font-sans font-black tracking-tight text-transparent bg-clip-text bg-gradient-to-r from-white to-slate-400">Market Overview</h1>
            <p class="mt-2 text-slate-400 text-sm max-w-xl">Visualizing market capitalizations and daily performance across the entire exchange.</p>
          </div>
          <.link navigate="/" class="text-sm font-bold bg-slate-800 text-white px-5 py-2.5 rounded-full border border-slate-700 hover:bg-slate-700 hover:border-slate-600 transition-all shadow-lg flex items-center gap-2 whitespace-nowrap">
            &larr; Return Home
          </.link>
        </div>

        <div class="relative w-full h-[750px] border border-white/10 rounded-3xl bg-slate-900/30 backdrop-blur-sm shadow-2xl p-4 overflow-hidden">
          <div id="market-heatmap-container" 
               class="w-full h-full relative z-10"
               phx-hook="MarketHeatmap"
               phx-update="ignore"
               data-tickers={@tickers_json}>
          </div>
        </div>

        <div class="mt-4 flex justify-between items-center text-xs font-bold tracking-widest text-slate-500 uppercase px-2">
          <span>&#9632; Red = Negative</span>
          <.link navigate="/network" class="text-emerald-400 hover:text-emerald-300 transition-colors font-bold">
            Explore Ownership Networks &rarr;
          </.link>
          <span>&#9632; Green = Positive</span>
        </div>
      </div>
    </div>
    """
  end
end
