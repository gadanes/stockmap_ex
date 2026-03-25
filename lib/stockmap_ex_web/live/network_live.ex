defmodule StockmapExWeb.NetworkLive do
  use StockmapExWeb, :live_view
  alias StockmapEx.Market

  def mount(_params, _session, socket) do
    graph_data = Market.get_network_graph_data()

    {:ok,
     socket
     |> assign(:page_title, "Ownership Network")
     |> assign(:filter_type, "ticker")
     |> assign(:filter_value, "")
     |> assign(:tickers, Market.list_ticker_options())
     |> assign(:investors, Market.list_investor_options())
     |> assign(:graph_json, Jason.encode!(graph_data))}
  end

  def handle_event("filter_change", %{"filter_type" => type, "filter_value" => val}, socket) do
    graph_data = Market.get_network_graph_data(type, val)
    
    {:noreply,
     socket
     |> assign(:filter_type, type)
     |> assign(:filter_value, val)
     |> push_event("update_graph", %{graph: Jason.encode!(graph_data)})}
  end

  def handle_event("submit_filter", %{"filter_type" => type, "filter_value" => val}, socket) do
    graph_data = Market.get_network_graph_data(type, val)
    
    {:noreply,
     socket
     |> assign(:filter_type, type)
     |> assign(:filter_value, val)
     |> push_event("update_graph", %{graph: Jason.encode!(graph_data)})}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-950 text-slate-50 font-sans selection:bg-emerald-500/30 py-8">
      <div class="max-w-7xl mx-auto px-6 relative z-10">
        <!-- Header -->
        <div class="mb-8 flex flex-col md:flex-row md:justify-between md:items-end gap-6">
          <div>
            <div class="inline-flex items-center rounded-full border border-emerald-500/30 bg-emerald-500/10 px-3 py-1 text-[10px] font-bold text-emerald-400 mb-3 tracking-widest uppercase">
              Graph Engine
            </div>
            <h1 class="text-4xl font-sans font-black tracking-tight text-transparent bg-clip-text bg-gradient-to-r from-white to-slate-400">Ownership Network</h1>
            <p class="mt-2 text-slate-400 text-sm max-w-xl">Force-directed relational mapping of major shareholders and corporate entities.</p>
          </div>
          <.link navigate="/" class="text-sm font-bold bg-slate-800 text-white px-5 py-2.5 rounded-full border border-slate-700 hover:bg-slate-700 hover:border-slate-600 transition-all shadow-lg flex items-center gap-2 whitespace-nowrap">
            &larr; Return Home
          </.link>
        </div>

        <!-- Filter Form -->
        <div class="mb-8 p-6 rounded-3xl bg-slate-900/60 backdrop-blur-xl border border-white/5 shadow-2xl relative overflow-hidden">
          <div class="absolute top-0 right-0 w-64 h-64 bg-emerald-500/5 rounded-full blur-3xl -translate-y-1/2 translate-x-1/2"></div>
          <form phx-change="filter_change" phx-submit="submit_filter" class="relative z-10 flex flex-col sm:flex-row gap-6 items-end">
            <div class="flex-1 w-full">
              <label class="block text-xs font-bold tracking-widest text-slate-400 uppercase mb-2">Filter Type</label>
              <select name="filter_type" class="block w-full rounded-xl border-slate-700 bg-slate-950 text-white shadow-inner focus:border-emerald-500 focus:ring-emerald-500 sm:text-sm transition-colors py-2.5">
                <option value="ticker" selected={@filter_type == "ticker"}>By Ticker Symbol</option>
                <option value="investor" selected={@filter_type == "investor"}>By Investor Name</option>
              </select>
            </div>
            <div class="flex-[3] w-full">
              <label class="block text-xs font-bold tracking-widest text-slate-400 uppercase mb-2">Search Value</label>
              <select name="filter_value" class="block w-full rounded-xl border-slate-700 bg-slate-950 text-white shadow-inner focus:border-emerald-500 focus:ring-emerald-500 sm:text-sm transition-colors py-2.5">
                <option value="">-- Global Market View --</option>
                <%= if @filter_type == "ticker" do %>
                  <%= for t <- @tickers do %>
                    <option value={t.symbol} selected={@filter_value == t.symbol}><%= t.symbol %> - <%= t.company_name %></option>
                  <% end %>
                <% else %>
                  <%= for inv <- @investors do %>
                    <option value={inv} selected={@filter_value == inv}><%= inv %></option>
                  <% end %>
                <% end %>
              </select>
            </div>
          </form>
        </div>

        <!-- Graph Container -->
        <div class="relative w-full h-[700px] border border-white/10 rounded-3xl bg-slate-900/30 backdrop-blur-sm shadow-2xl p-2 overflow-hidden">
          <div id="network-graph-container" 
               class="w-full h-full relative z-10"
               phx-hook="NetworkGraph"
               phx-update="ignore"
               data-theme="dark"
               data-graph={@graph_json}>
          </div>
        </div>
      </div>
    </div>
    """
  end
end
