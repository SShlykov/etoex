defmodule Etoex.Transport do
  @type method :: :get | :delete | :post | :put | :patch
  @type headers :: list({binary(), binary()})
  @type response :: %{status: non_neg_integer(), body: any(), headers: headers()}

  @callback request(
              client :: Etoex.Client.t(),
              method(),
              path :: binary(),
              body :: any(),
              headers(),
              opts :: keyword()
            ) :: {:ok, response()} | {:error, term()}
end
