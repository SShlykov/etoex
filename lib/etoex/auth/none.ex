defmodule Etoex.Auth.None do
  @behaviour Etoex.Auth
  def headers(_ctx, _opts), do: []
end
