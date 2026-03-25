defmodule StockmapExWeb.PageController do
  use StockmapExWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
