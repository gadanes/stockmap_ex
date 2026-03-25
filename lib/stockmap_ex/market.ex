defmodule StockmapEx.Market do
  @moduledoc """
  The Market context for retrieving tickers and their ownership network.
  """

  import Ecto.Query, warn: false
  alias StockmapEx.Repo

  alias StockmapEx.Market.Ticker
  alias StockmapEx.Market.Ownership
  alias StockmapEx.Market.Investor

  @doc """
  Returns all tickers with positive market caps, mapped into a structure suitable for the Heatmap.
  """
  def list_tickers_for_heatmap do
    Repo.all(
      from t in Ticker,
        where: t.market_cap > 0,
        select: %{
          name: t.symbol,
          companyName: t.company_name,
          size: t.market_cap,
          percentChange: t.percent_change,
          sector: t.sector,
          currentPrice: t.current_price
        }
    )
  end

  @doc """
  Fetches nodes and links for the ownership network graph.
  Supports filtering by `ticker` (shows portfolio of all investors in that ticker)
  or `investor` (shows all co-investors in the companies that investor owns).
  """
  def get_network_graph_data(filter_type \\ nil, filter_value \\ nil) do
    import Ecto.Query

    excluded_terms = ["%Masyarakat%", "%Treasury%"]

    edges =
      cond do
        filter_type == "ticker" and is_binary(filter_value) and filter_value != "" ->
          # 1. Find all investors for this ticker
          investor_names =
            Repo.all(from e in StockmapEx.Market.NetworkEdge, where: e.target_node_id == ^filter_value, select: e.source_node_id)

          # 2. Find all edges for those investors
          Repo.all(
            from e in StockmapEx.Market.NetworkEdge,
              where: e.source_node_id in ^investor_names and
                     not like(e.source_node_id, "%Masyarakat%") and
                     not like(e.source_node_id, "%Treasury%")
          )

        filter_type == "investor" and is_binary(filter_value) and filter_value != "" ->
          # 1. Find all tickers for this investor
          ticker_names =
            Repo.all(from e in StockmapEx.Market.NetworkEdge, where: e.source_node_id == ^filter_value, select: e.target_node_id)

          # 2. Find all edges for those tickers
          Repo.all(
            from e in StockmapEx.Market.NetworkEdge,
              where: e.target_node_id in ^ticker_names and
                     not like(e.source_node_id, "%Masyarakat%") and
                     not like(e.source_node_id, "%Treasury%")
          )

        true ->
          # Default: top 15 tickers to keep graph manageable
          top_tickers = Repo.all(from t in Ticker, order_by: [desc: t.market_cap], limit: 15, select: t.symbol)
          Repo.all(
            from e in StockmapEx.Market.NetworkEdge, 
              where: e.target_node_id in ^top_tickers and
                     not like(e.source_node_id, "%Masyarakat%") and
                     not like(e.source_node_id, "%Treasury%")
          )
      end

    nodes_map =
      Enum.reduce(edges, %{}, fn edge, acc ->
        acc
        |> Map.put_new(edge.source_node_id, %{id: edge.source_node_id, group: "center", radius: 40})
        |> Map.put_new(edge.target_node_id, %{id: edge.target_node_id, group: "peripheral", radius: 25})
      end)

    %{
      nodes: Map.values(nodes_map),
      links: Enum.map(edges, fn e -> %{source: e.source_node_id, target: e.target_node_id, value: e.weight} end)
    }
  end

  def list_ticker_options do
    Repo.all(from t in Ticker, select: %{symbol: t.symbol, company_name: t.company_name}, order_by: t.symbol)
  end

  def list_investor_options do
    # Only get unique investors who hold non-zero weights, excluding Masyarakat and Treasury
    Repo.all(
      from e in StockmapEx.Market.NetworkEdge,
        where: not like(e.source_node_id, "%Masyarakat%") and not like(e.source_node_id, "%Treasury%"),
        distinct: true,
        select: e.source_node_id,
        order_by: e.source_node_id
    )
  end
end
