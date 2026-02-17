defmodule Etoex.Value do
  def to_string(nil), do: nil
  def to_string(v) when is_binary(v), do: v
  def to_string(v) when is_integer(v) or is_float(v), do: Kernel.to_string(v)
  def to_string(v) when is_boolean(v), do: if(v, do: "true", else: "false")

  def to_string(v) when is_map(v) or is_list(v) do
    case Jason.encode(v) do
      {:ok, json} -> json
      _ -> inspect(v, pretty: true, limit: :infinity)
    end
  end

  def to_string(v), do: inspect(v, pretty: true, limit: :infinity)
end
