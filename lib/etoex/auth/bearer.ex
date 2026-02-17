defmodule Etoex.Auth.Bearer do
  @behaviour Etoex.Auth

  def headers(_ctx, opts) do
    header_name = Keyword.get(opts, :header, "authorization")

    token =
      case Keyword.get(opts, :token) do
        t when is_binary(t) -> t
        fun when is_function(fun, 0) -> fun.()
        nil -> ""
      end

    if token == "" do
      []
    else
      [{header_name, "Bearer " <> token}]
    end
  end
end
