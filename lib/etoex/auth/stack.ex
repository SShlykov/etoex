defmodule Etoex.Auth.Stack do
  @behaviour Etoex.Auth

  @doc """
  opts: [auth: [{Mod1, opts1}, {Mod2, opts2}, ...]] или просто список tuple в opts
  Пример:
    auth: {Etoex.Auth.Stack, auth: [
      {Etoex.Auth.Bearer, token: "..."},
      {Etoex.Auth.StaticHeaders, headers: %{...}}
    ]}
  """
  def headers(ctx, opts) do
    stack = Keyword.get(opts, :auth, [])

    Enum.flat_map(stack, fn
      {mod, mod_opts} -> mod.headers(ctx, mod_opts)
      mod when is_atom(mod) -> mod.headers(ctx, [])
    end)
  end
end
