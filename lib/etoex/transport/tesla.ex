defmodule Etoex.Transport.Tesla do
  @behaviour Etoex.Transport

  alias Etoex.{Client, Headers}

  def request(%Client{} = c, method, path, body, headers, _opts) do
    {body2, headers2} = normalize_body_and_headers(body, headers)

    middlewares =
      [
        {Tesla.Middleware.BaseUrl, c.base_url},
        (c.json && Tesla.Middleware.JSON) || nil,
        {Tesla.Middleware.Headers, headers2}
      ]
      |> Enum.reject(&is_nil/1)

    adapter_opts =
      []
      |> Keyword.put(:recv_timeout, c.recv_timeout)
      |> Keyword.merge(c.transport_opts)
      |> Keyword.merge(tls_to_adapter_opts(c.tls))

    client = Tesla.client(middlewares, {Tesla.Adapter.Hackney, adapter_opts})

    req =
      [method: method, url: path]
      |> maybe_put(:body, body2)

    case Tesla.request(client, req) do
      {:ok, res} -> {:ok, %{status: res.status, body: res.body, headers: res.headers || []}}
      {:error, err} -> {:error, err}
    end
  end

  defp normalize_body_and_headers({:form, params}, headers)
       when is_map(params) or is_list(params) do
    encoded = URI.encode_query(params)
    headers2 = Headers.merge(headers, [{"content-type", "application/x-www-form-urlencoded"}])
    {encoded, headers2}
  end

  defp normalize_body_and_headers(body, headers), do: {body, headers}

  defp maybe_put(opts, _k, nil), do: opts
  defp maybe_put(opts, k, v), do: Keyword.put(opts, k, v)

  defp tls_to_adapter_opts([]), do: []

  defp tls_to_adapter_opts(tls_opts) when is_list(tls_opts) do
    # для hackney
    [ssl_options: tls_opts]
  end
end
