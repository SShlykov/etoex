defmodule Etoex.Auth do
  @callback headers(ctx :: map(), opts :: keyword()) :: list({binary(), binary()})
end
