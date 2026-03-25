defmodule StockmapEx.Market.Ownership do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: false}
  schema "Ownership" do
    field :share_count, :integer, source: :shareCount
    field :percentage, :float
    field :reported_date, :utc_datetime, source: :reportedDate

    belongs_to :ticker, StockmapEx.Market.Ticker, foreign_key: :tickerId, references: :id, type: :string
    belongs_to :investor, StockmapEx.Market.Investor, foreign_key: :investorId, references: :id, type: :string
  end
end
