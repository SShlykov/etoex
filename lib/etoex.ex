defmodule Etoex do
  @moduledoc """
  Etoex — библиотека для последовательного выполнения HTTP-операций
  с поддержкой:
  - assigns + интерполяция `<VAR>`
  - save переменных из ответа по JSONPath
  - динамический `func` для вычисления path/body на основе предыдущих результатов
  - разные схемы аутентификации (Bearer / Static headers / Stack)
  - транспорт через Tesla (и Mock для тестов)
  - опциональный draw/Livebook (Kino)
  """

  alias Etoex.{Client, Runner, Operation}

  @type report :: %Runner.Report{}

  def client(opts), do: Client.new(opts)

  @doc """
  Выполняет операции. Возвращает {:ok, %Etoex.Runner.Report{results: [{idx, %Result{}}], assigns: map()}}
  """
  def run(%Client{} = client, operations) when is_list(operations) do
    ops = Enum.map(operations, &Operation.normalize/1)
    Runner.run(client, ops)
  end

  def run!(%Client{} = client, operations) do
    case run(client, operations) do
      {:ok, report} -> report
      {:error, err} -> raise RuntimeError, "Etoex.run!/2 failed: #{inspect(err)}"
    end
  end

  @doc """
  Legacy-совместимость: вернуть только results map (idx => result_struct).
  """
  def call(%Client{} = client, operations) do
    {:ok, report} = run(client, operations)
    report.results |> Map.new()
  end

  @doc """
  Livebook helper: рисует результаты через Kino (если зависимость подключена).
  """
  def draw(%Client{} = client, operations, opts \\ []) do
    unless Code.ensure_loaded?(Etoex.Livebook.Kino) do
      raise """
      Etoex.Livebook.Kino недоступен.
      Добавь зависимость {:kino, "~> 0.12"} в проект, где вызываешь Etoex.draw/3.
      """
    end

    {:ok, report} = run(client, operations)
    Etoex.Livebook.Kino.draw(report.results, opts)
  end
end
