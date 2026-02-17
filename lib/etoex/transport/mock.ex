defmodule Etoex.Transport.Mock do
  @behaviour Etoex.Transport

  @doc """
  Простейший mock: ожидает, что в client.transport_opts лежит функция:
    fn method, path, body, headers -> {:ok, %{status: 200, body: ..., headers: []}} end
  """
  def request(%Etoex.Client{transport_opts: opts}, method, path, body, headers, _req_opts) do
    fun = Keyword.get(opts, :fun)

    if is_function(fun, 4) do
      fun.(method, path, body, headers)
    else
      {:error, :mock_fun_not_configured}
    end
  end
end
