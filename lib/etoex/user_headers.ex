defmodule Etoex.UserHeaders do
  alias Etoex.Value

  def from_user(nil), do: []

  def from_user(%{} = u) do
    []
    |> maybe_add("X-User-Id", pick(u, [:id, "id"]))
    |> maybe_add("X-User-Name", pick(u, [:name, "name"]))
    |> maybe_add("X-User-Account-Id", pick(u, [:account_id, "account_id"]))
    |> maybe_add("X-User-Role", pick(u, [:role, "role"]))
    |> maybe_add("X-User-Composite-Role", pick(u, [:composite_role, "composite_role"]))
    |> maybe_add("X-Locale", pick(u, [:locale, "locale"]))
    |> add_extra_headers(u)
  end

  defp pick(map, [k1, k2]) do
    Map.get(map, k1) || Map.get(map, k2)
  end

  defp maybe_add(headers, _k, nil), do: headers
  defp maybe_add(headers, k, v), do: headers ++ [{k, Value.to_string(v)}]

  # если юзер передал готовые headers: %{headers: [{"X-A","1"}]} или %{"headers" => ...}
  defp add_extra_headers(headers, u) do
    extra = Map.get(u, :headers) || Map.get(u, "headers") || []
    headers ++ Enum.map(extra, fn {k, v} -> {to_string(k), Value.to_string(v)} end)
  end
end
