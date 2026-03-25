defmodule StockmapEx.Market.Investor do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: false}
  schema "Investor" do
    field :name, :string
    field :type, :string
    field :origin, :string

    has_many :ownerships, StockmapEx.Market.Ownership, foreign_key: :investorId
  end
end
