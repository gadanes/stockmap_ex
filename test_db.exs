StockmapEx.Repo.start_link()
IO.inspect(StockmapEx.Market.list_tickers_for_heatmap() |> Enum.take(3))
