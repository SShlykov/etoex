if Code.ensure_compiled(Kino) do
  defmodule Etoex.Livebook.Kino do
    alias Etoex.Result

    def draw(results, opts \\ []) do
      results
      |> Enum.sort_by(fn {idx, _} -> idx end)
      |> Enum.map(&format_one(&1, opts))
      |> Enum.map(&[&1, Kino.Markdown.new("----")])
      |> List.flatten()
      |> (fn xs -> [Kino.Markdown.new("----") | xs] end).()
      |> Kino.Layout.grid()
    end

    defp format_one({idx, %Result{} = res}, opts) do
      icon =
        cond do
          is_integer(res.status) and res.status != 0 and res.status < 400 -> "🟢"
          is_integer(res.status) and res.status >= 400 and res.status < 500 -> "🔴"
          true -> "❌"
        end

      idx_label = " — Запрос #{idx + 1}"

      {code_tag, body_str} =
        case Jason.encode(res.body, opts) do
          {:ok, json} -> {"json", json}
          _ -> {"elixir", inspect(res.body, pretty: true, limit: :infinity)}
        end

      comment =
        case get_in(res.expected || %{}, [:comment]) do
          nil -> ""
          "" -> ""
          txt -> "\n**Комментарий:** #{txt}\n"
        end

      Kino.Markdown.new("""
      #{icon} #{res.status}#{idx_label}
      #{String.upcase("#{res.method}")}
      #{res.path}
      #{comment}

      **Response body**:

      ```#{code_tag}
      #{body_str}
      ```
      """)
    end
  end
end
