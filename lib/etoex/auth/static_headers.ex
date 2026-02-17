defmodule Etoex.Auth.StaticHeaders do
  @behaviour Etoex.Auth
  alias Etoex.Headers

  def headers(_ctx, opts) do
    Headers.to_list(Keyword.get(opts, :headers, %{}))
  end
end
