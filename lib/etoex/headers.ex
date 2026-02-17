defmodule Etoex.Headers do
  alias Etoex.Value

  def to_list(nil), do: []
  def to_list(list) when is_list(list), do: Enum.map(list, &normalize_pair/1)
  def to_list(map) when is_map(map), do: map |> Enum.map(&normalize_pair/1)

  defp normalize_pair({k, v}), do: {to_string(k), Value.to_string(v) || ""}

  @doc """
  Склеивает несколько наборов заголовков.
  - ключи сравниваются case-insensitive
  - последний побеждает
  - порядок детерминированный: по первому появлению ключа
  """
  def merge(l1, l2 \\ [], l3 \\ []) do
    merge_many([l1, l2, l3])
  end

  def merge_many(lists) when is_list(lists) do
    {map, order} =
      Enum.reduce(lists, {%{}, []}, fn list, {m, order} ->
        Enum.reduce(list || [], {m, order}, fn {k, v}, {m2, ord2} ->
          nk = k |> to_string() |> String.downcase()
          ord2 = if Map.has_key?(m2, nk), do: ord2, else: ord2 ++ [nk]
          {Map.put(m2, nk, {k, v}), ord2}
        end)
      end)

    Enum.map(order, fn nk -> Map.fetch!(map, nk) end)
  end
end
