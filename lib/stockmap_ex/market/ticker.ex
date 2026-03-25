defmodule StockmapEx.Market.Ticker do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: false}
  schema "Ticker" do
    field :symbol, :string
    field :company_name, :string, source: :companyName
    field :market_cap, :integer, source: :marketCap
    field :sector, :string
    field :current_price, :float, source: :currentPrice
    field :percent_change, :float, source: :percentChange
    field :is_free_float, :boolean, source: :isFreeFloat

    has_many :ownerships, StockmapEx.Market.Ownership, foreign_key: :tickerId
  end
end
