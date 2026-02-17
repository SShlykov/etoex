defmodule Etoex.Client do
  @enforce_keys [:base_url]
  defstruct base_url: nil,
            transport: Etoex.Transport.Tesla,
            transport_opts: [],
            auth: {Etoex.Auth.None, []},
            default_headers: [],
            recv_timeout: 90_000,
            tls: [],
            json: true

  @type t :: %__MODULE__{
          base_url: String.t(),
          transport: module(),
          transport_opts: keyword(),
          auth: {module(), keyword()},
          default_headers: list(),
          recv_timeout: non_neg_integer(),
          tls: keyword(),
          json: boolean()
        }

  def new(%__MODULE__{} = c), do: c
  def new(opts) when is_list(opts), do: struct!(__MODULE__, opts)
end
