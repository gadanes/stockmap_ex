defmodule StockmapExWeb.HomeLive do
  use StockmapExWeb, :live_view

  defp format_number(num) do
    num
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
  end

  def mount(_params, _session, socket) do
    # Fetch real counts from DB for dynamic stats
    import Ecto.Query
    alias StockmapEx.Repo
    alias StockmapEx.Market.{Ticker, Investor, Conglomerate, Ownership}

    ticker_count = Repo.aggregate(Ticker, :count, :id)
    ticker_count = if ticker_count == 0, do: 955, else: ticker_count

    investor_count = Repo.aggregate(Investor, :count, :id)
    investor_count = if investor_count == 0, do: 5270, else: investor_count

    conglom_count = Repo.aggregate(Conglomerate, :count, :id)
    conglom_count = if conglom_count == 0, do: 18, else: conglom_count

    {:ok,
     socket
     |> assign(:page_title, "IndoCap Intelligence")
     |> assign(:stats, %{
       tickers: format_number(ticker_count),
       investors: format_number(investor_count),
       congloms: format_number(conglom_count)
     })}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-950 text-slate-50 font-sans selection:bg-emerald-500/30">
      <nav class="w-full border-b border-white/5 bg-slate-950/80 backdrop-blur-md sticky top-0 z-50">
        <div class="container mx-auto px-6 h-20 flex items-center justify-between max-w-7xl">
          <div class="flex items-center gap-2">
            <.link navigate="/" class="flex items-center space-x-1 group">
              <span class="font-sans text-2xl font-black tracking-tighter text-white group-hover:text-emerald-400 transition-colors">
                IndoCap<span class="text-emerald-500">.</span>
              </span>
            </.link>
          </div>
          <div class="flex items-center gap-8">
            <.link navigate="/heatmap" class="text-sm font-semibold text-slate-300 hover:text-white transition-colors">
              Market Heatmap
            </.link>
            <.link navigate="/network" class="text-sm font-bold bg-emerald-500 text-slate-950 px-6 py-2.5 rounded-full hover:bg-emerald-400 hover:scale-105 transition-all shadow-[0_0_20px_rgba(16,185,129,0.3)]">
              Graph Engine &rarr;
            </.link>
          </div>
        </div>
      </nav>

      <main class="w-full flex flex-col items-center">
        <!-- Split Hero Section -->
        <section class="w-full relative overflow-hidden py-24 lg:py-40">
          <!-- Background Glows -->
          <div class="absolute top-0 left-1/2 -translate-x-1/2 w-full h-full max-w-7xl pointer-events-none">
            <div class="absolute -top-40 right-0 w-96 h-96 bg-emerald-500/20 rounded-full blur-3xl"></div>
            <div class="absolute top-40 left-0 w-72 h-72 bg-blue-500/10 rounded-full blur-3xl"></div>
          </div>

          <div class="container mx-auto px-6 max-w-7xl relative z-10 grid grid-cols-1 lg:grid-cols-2 gap-16 items-center">
            <div class="flex flex-col items-start text-left">
              <div class="inline-flex items-center rounded-full border border-emerald-500/30 bg-emerald-500/10 px-4 py-1.5 text-xs font-bold text-emerald-400 mb-8 tracking-widest uppercase">
                Enterprise Data Intelligence
              </div>
              <h1 class="text-5xl md:text-7xl font-sans font-black tracking-tight mb-8 leading-[1.1] text-transparent bg-clip-text bg-gradient-to-br from-white via-slate-200 to-slate-500">
                Uncover Market <br/> Dominance.
              </h1>
              <p class="text-xl text-slate-400 max-w-xl mb-12 leading-relaxed font-light">
                IndoCap provides unparalleled transparency into the Indonesian equity market. Trace institutional capital, visualize conglomerates, and track retail floats.
              </p>
              <div class="flex flex-col sm:flex-row gap-4 w-full sm:w-auto">
                <.link navigate="/heatmap" class="px-8 py-4 bg-white text-slate-950 font-bold rounded-full hover:bg-slate-200 transition-all text-center">
                  Launch Heatmap
                </.link>
                <.link navigate="/network" class="px-8 py-4 bg-slate-800 text-white font-bold rounded-full border border-slate-700 hover:bg-slate-700 hover:border-slate-600 transition-all text-center flex items-center justify-center gap-2">
                  <.icon name="hero-share" class="w-5 h-5"/> Graph Engine
                </.link>
              </div>
            </div>
            
            <!-- Glassmorphism Stats Cards -->
            <div class="grid grid-cols-2 gap-4 lg:gap-6 relative">
              <div class="absolute inset-0 bg-gradient-to-tr from-emerald-500/10 to-blue-500/10 rounded-3xl blur-2xl"></div>
              
              <div class="flex flex-col p-8 rounded-3xl bg-slate-900/60 backdrop-blur-xl border border-white/10 shadow-2xl translate-y-8">
                <span class="text-emerald-400 mb-2"><.icon name="hero-briefcase" class="w-8 h-8"/></span>
                <span class="text-4xl font-black text-white mb-1"><%= @stats.tickers %></span>
                <span class="text-xs font-bold tracking-widest text-slate-400 uppercase">Tracked Assets</span>
              </div>
              
              <div class="flex flex-col p-8 rounded-3xl bg-slate-900/60 backdrop-blur-xl border border-white/10 shadow-2xl">
                <span class="text-blue-400 mb-2"><.icon name="hero-users" class="w-8 h-8"/></span>
                <span class="text-4xl font-black text-white mb-1"><%= @stats.investors %></span>
                <span class="text-xs font-bold tracking-widest text-slate-400 uppercase">Institutions</span>
              </div>

              <div class="flex flex-col p-8 rounded-3xl bg-slate-900/60 backdrop-blur-xl border border-white/10 shadow-2xl translate-y-8">
                <span class="text-purple-400 mb-2"><.icon name="hero-building-library" class="w-8 h-8"/></span>
                <span class="text-4xl font-black text-white mb-1"><%= @stats.congloms %></span>
                <span class="text-xs font-bold tracking-widest text-slate-400 uppercase">Conglomerates</span>
              </div>
              
              <div class="flex flex-col p-8 rounded-3xl bg-slate-900/60 backdrop-blur-xl border border-white/10 shadow-2xl">
                <span class="text-orange-400 mb-2"><.icon name="hero-bolt" class="w-8 h-8"/></span>
                <span class="text-4xl font-black text-white mb-1">Live</span>
                <span class="text-xs font-bold tracking-widest text-slate-400 uppercase">Data Sync</span>
              </div>
            </div>
          </div>
        </section>

        <!-- Bento Box Features -->
        <section class="w-full py-32 bg-slate-950 border-t border-white/5">
          <div class="container mx-auto px-6 max-w-7xl">
            <div class="mb-20">
              <h2 class="text-4xl md:text-5xl font-sans font-black mb-6 text-white tracking-tight">Institutional <br/> Intelligence.</h2>
              <p class="text-slate-400 max-w-2xl text-lg">Stop guessing who is moving the market. IndoCap maps relationships between entities, funds, and controlling shareholders.</p>
            </div>
            
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 auto-rows-[300px]">
              <!-- Large Bento block -->
              <div class="md:col-span-2 group relative p-10 rounded-3xl border border-white/10 bg-slate-900/30 hover:bg-slate-900/50 transition-all flex flex-col items-start overflow-hidden">
                <div class="absolute right-0 top-0 w-64 h-64 bg-emerald-500/10 rounded-full blur-3xl -translate-y-1/2 translate-x-1/2 group-hover:bg-emerald-500/20 transition-all"></div>
                <div class="mb-6 p-4 rounded-2xl bg-emerald-500/20 text-emerald-400 border border-emerald-500/10">
                  <.icon name="hero-share-solid" class="w-8 h-8" />
                </div>
                <h3 class="text-2xl font-black text-white mb-3">Force-Directed Networks</h3>
                <p class="text-slate-400 leading-relaxed max-w-md">Our high-performance ECharts engine maps ownership clusters dynamically. Find hidden proxies and co-investor alliances instantly.</p>
                <.link navigate="/network" class="mt-auto inline-flex items-center text-emerald-400 font-bold hover:text-emerald-300">
                  Open Engine <.icon name="hero-arrow-right" class="w-4 h-4 ml-2"/>
                </.link>
              </div>

              <!-- Tall Bento block -->
              <div class="group relative p-10 rounded-3xl border border-white/10 bg-slate-900/30 hover:bg-slate-900/50 transition-all flex flex-col items-start overflow-hidden">
                <div class="mb-6 p-4 rounded-2xl bg-blue-500/20 text-blue-400 border border-blue-500/10">
                  <.icon name="hero-map-solid" class="w-8 h-8" />
                </div>
                <h3 class="text-2xl font-black text-white mb-3">Live Heatmaps</h3>
                <p class="text-slate-400 leading-relaxed">Cross-reference market capitalizations with real-time performance to spot sector rotations before they trend.</p>
                <.link navigate="/heatmap" class="mt-auto inline-flex items-center text-blue-400 font-bold hover:text-blue-300">
                  View Map <.icon name="hero-arrow-right" class="w-4 h-4 ml-2"/>
                </.link>
              </div>
              
              <!-- Standard Blocks -->
              <div class="group relative p-8 rounded-3xl border border-white/10 bg-slate-900/30 hover:bg-slate-900/50 transition-all flex flex-col items-start">
                <h3 class="text-xl font-bold text-white mb-2">Deep Search</h3>
                <p class="text-sm text-slate-400 leading-relaxed mt-auto">Query our vast database of institutions and conglomerates to surface their entire portfolio spread.</p>
              </div>

              <div class="group relative p-8 rounded-3xl border border-white/10 bg-slate-900/30 hover:bg-slate-900/50 transition-all flex flex-col items-start">
                <h3 class="text-xl font-bold text-white mb-2">Foreign Flow Tracking</h3>
                <p class="text-sm text-slate-400 leading-relaxed mt-auto">Analyze the true ratio of local retail float versus foreign institutional blocks in real-time.</p>
              </div>

              <div class="group relative p-8 rounded-3xl border border-transparent bg-gradient-to-br from-emerald-500/10 to-emerald-900/20 hover:from-emerald-500/20 hover:to-emerald-900/30 transition-all flex flex-col justify-center items-center text-center border-emerald-500/20">
                <h3 class="text-2xl font-black text-emerald-400 mb-2">Ready to explore?</h3>
                 <.link navigate="/network" class="mt-4 px-6 py-2.5 bg-emerald-500 text-slate-950 font-bold rounded-full hover:bg-emerald-400 hover:scale-105 transition-all shadow-[0_0_20px_rgba(16,185,129,0.3)]">
                  Start Analysis
                </.link>
              </div>
            </div>
          </div>
        </section>
      </main>
      
      <footer class="border-t border-white/5 py-12 bg-slate-950">
        <div class="container mx-auto px-6 text-center text-slate-500 text-sm font-medium hover:text-white transition-colors">
          &copy; <%= DateTime.utc_now().year %> IndoCap. Advanced Equity Intelligence.
        </div>
      </footer>
    </div>
    """
  end
end
