defmodule Etoex.HTTP do
  @type method :: :get | :post | :put | :delete | :patch
  @type headers :: [{binary(), binary()}]
  @type response :: %{status: non_neg_integer(), body: any(), headers: headers}

  @callback request(
              client :: Etoex.Client.t(),
              method,
              path :: binary(),
              body :: any(),
              headers,
              opts :: keyword()
            ) ::
              {:ok, response} | {:error, term()}
end
