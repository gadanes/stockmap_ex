defmodule StockmapEx.Market.NetworkEdge do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: false}
  schema "NetworkEdge" do
    field :source_node_id, :string, source: :sourceNodeId
    field :target_node_id, :string, source: :targetNodeId
    field :relationship_type, :string, source: :relationshipType
    field :weight, :float
  end
end
