defmodule Etoex.Operation do
  @moduledoc """
  Операция = один запрос + метаданные (user/save/expected/func/opts)
  """

  @enforce_keys [:request]
  defstruct request: nil,
            user: nil,
            save: %{},
            expected: nil,
            func: nil,
            opts: []

  @type method :: :get | :delete | :post | :put | :patch
  @type request :: {method(), String.t()} | {method(), String.t(), any()}

  @type t :: %__MODULE__{
          request: request(),
          user: map() | nil,
          save: map(),
          expected: map() | nil,
          func: nil | function() | {module(), atom()} | {module(), atom(), list()},
          opts: keyword()
        }

  def normalize(%__MODULE__{} = op), do: op

  def normalize(%{} = map) do
    struct!(__MODULE__, map)
  end

  def normalize({method, path} = req)
      when method in [:get, :delete] and is_binary(path) do
    %__MODULE__{request: req}
  end

  def normalize({method, path, _body} = req)
      when method in [:post, :put, :patch] and is_binary(path) do
    %__MODULE__{request: req}
  end
end
