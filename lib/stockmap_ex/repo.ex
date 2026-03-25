defmodule StockmapEx.Repo do
  use Ecto.Repo,
    otp_app: :stockmap_ex,
    adapter: Ecto.Adapters.SQLite3
end
