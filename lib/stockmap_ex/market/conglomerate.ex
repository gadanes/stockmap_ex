defmodule StockmapEx.Market.Conglomerate do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: false}
  schema "Conglomerate" do
    field :name, :string
  end
end
