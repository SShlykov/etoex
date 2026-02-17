defmodule Etoex.Result do
  alias Etoex.{JsonPath, Value, Template}

  @enforce_keys [:method, :path, :status, :body]
  defstruct method: nil,
            path: nil,
            status: 0,
            body: nil,
            expected: nil,
            response_headers: []

  @type t :: %__MODULE__{
          method: atom(),
          path: String.t(),
          status: non_neg_integer(),
          body: any(),
          expected: map() | nil,
          response_headers: list()
        }

  def ok(method, path, %{status: status, body: body, headers: rh}, expected) do
    %__MODULE__{
      method: method,
      path: path,
      status: status,
      body: body,
      expected: expected,
      response_headers: rh || []
    }
  end

  def error(method, path, err, expected) do
    %__MODULE__{
      method: method,
      path: path,
      status: 0,
      body: err,
      expected: expected,
      response_headers: []
    }
  end

  @doc """
  save: %{ "VAR" => "data.items[0].id", "TOKEN" => ["data","token"] }
  Ключи VAR нормализуем в строки.
  """
  def maybe_save_assigns(%__MODULE__{} = res, assigns, save) do
    assigns = Template.normalize_assigns(assigns)
    save = normalize_save(save)

    cond do
      map_size(save) == 0 ->
        {res, assigns}

      is_nil(res.body) ->
        {res, assigns}

      true ->
        new_vars =
          Enum.reduce(save, %{}, fn {var, path}, acc ->
            case JsonPath.get(res.body, path) do
              nil -> acc
              val -> Map.put(acc, var, Value.to_string(val))
            end
          end)

        {res, Map.merge(assigns, new_vars)}
    end
  end

  defp normalize_save(nil), do: %{}

  defp normalize_save(%{} = m) do
    Enum.into(m, %{}, fn {k, v} -> {to_string(k), v} end)
  end

  defp normalize_save(_), do: %{}
end
