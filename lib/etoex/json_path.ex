defmodule Etoex.JsonPath do
  @moduledoc false

  def get(body, path) do
    tokens = parse(path)
    do_get(body, tokens)
  end

  def parse(nil), do: []

  # поддержка пути как списка токенов:
  # ["data","items",0,"id"] или [:data,:items,0,:id]
  # + страховка от charlist ('a.b') — превращаем в строку
  def parse(path) when is_list(path) do
    if Enum.all?(path, &is_integer/1) do
      path |> to_string() |> parse()
    else
      Enum.map(path, fn
        i when is_integer(i) -> i
        a when is_atom(a) -> Atom.to_string(a)
        s -> to_string(s)
      end)
    end
  end

  def parse(path) when is_binary(path) do
    path
    |> String.trim()
    |> do_parse([], "")
    |> Enum.reverse()
  end

  defp do_parse(<<>>, acc, buf), do: maybe_push_buf(acc, buf)

  defp do_parse(<<?., rest::binary>>, acc, buf) do
    do_parse(rest, maybe_push_buf(acc, buf), "")
  end

  defp do_parse(<<?[, rest::binary>>, acc, buf) do
    acc = maybe_push_buf(acc, buf)
    {idx_buf, rest2} = take_until_bracket_close(rest, "")
    acc = maybe_push_index(acc, idx_buf)
    do_parse(rest2, acc, "")
  end

  defp do_parse(<<c, rest::binary>>, acc, buf) do
    do_parse(rest, acc, buf <> <<c>>)
  end

  defp take_until_bracket_close(<<?], rest::binary>>, idx_buf), do: {idx_buf, rest}
  defp take_until_bracket_close(<<>>, idx_buf), do: {idx_buf, <<>>}

  defp take_until_bracket_close(<<c, rest::binary>>, idx_buf),
    do: take_until_bracket_close(rest, idx_buf <> <<c>>)

  defp maybe_push_buf(acc, ""), do: acc
  defp maybe_push_buf(acc, buf), do: [coerce_token(buf) | acc]

  defp maybe_push_index(acc, ""), do: acc
  defp maybe_push_index(acc, buf), do: [coerce_index(buf) | acc]

  defp coerce_token(buf) do
    case Integer.parse(buf) do
      {i, ""} -> i
      _ -> buf
    end
  end

  defp coerce_index(buf) do
    case Integer.parse(buf) do
      {i, ""} -> i
      _ -> buf
    end
  end

  defp do_get(val, []), do: val
  defp do_get(nil, _), do: nil

  defp do_get(list, [i | rest]) when is_list(list) do
    cond do
      is_integer(i) ->
        case Enum.fetch(list, i) do
          {:ok, v} -> do_get(v, rest)
          :error -> nil
        end

      is_binary(i) ->
        case Integer.parse(i) do
          {j, ""} ->
            case Enum.fetch(list, j) do
              {:ok, v} -> do_get(v, rest)
              :error -> nil
            end

          _ ->
            nil
        end

      true ->
        nil
    end
  end

  defp do_get(%{} = map, [k | rest]) do
    key = to_string(k)

    cond do
      Map.has_key?(map, key) ->
        do_get(map[key], rest)

      true ->
        try do
          atom = String.to_existing_atom(key)
          if Map.has_key?(map, atom), do: do_get(map[atom], rest), else: nil
        rescue
          ArgumentError -> nil
        end
    end
  end

  defp do_get(_other, _tokens), do: nil
end
