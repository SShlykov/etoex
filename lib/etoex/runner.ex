defmodule Etoex.Runner do
  alias Etoex.{Client, Operation, Result, Template, Headers, UserHeaders}

  defmodule Report do
    @enforce_keys [:results, :assigns]
    defstruct results: [], assigns: %{}
    @type t :: %__MODULE__{results: list({non_neg_integer(), Result.t()}), assigns: map()}
  end

  @spec run(Client.t(), list(Operation.t())) :: {:ok, Report.t()} | {:error, term()}
  def run(%Client{} = client, operations) when is_list(operations) do
    state = %{client: client, assigns: %{}, results: []}

    state2 =
      operations
      |> Enum.with_index()
      |> Enum.reduce(state, fn {op, idx}, st ->
        {res, assigns2} = exec_one(st, op)
        %{st | assigns: assigns2, results: st.results ++ [{idx, res}]}
      end)

    {:ok, %Report{results: state2.results, assigns: state2.assigns}}
  rescue
    e -> {:error, e}
  end

  defp exec_one(%{client: client, assigns: assigns, results: results}, %Operation{} = op) do
    assigns = Template.normalize_assigns(assigns)

    results_map = Map.new(results)
    ctx = %{assigns: assigns, results: results_map, user: op.user, operation: op}

    {auth_mod, auth_opts} = client.auth
    auth_headers = auth_mod.headers(ctx, auth_opts)

    headers =
      Headers.merge(
        Headers.to_list(client.default_headers),
        Headers.to_list(auth_headers),
        Headers.to_list(UserHeaders.from_user(op.user))
      )

    {method, req0} = normalize_request(op.request)

    req1 =
      case op.func do
        nil -> req0
        fun when is_function(fun, 2) -> fun.(req0, results_map)
        {m, f} -> apply(m, f, [req0, results_map])
        {m, f, extra} when is_list(extra) -> apply(m, f, [req0, results_map | extra])
      end

    # интерполяция
    path = Template.interpolate(req1.path, assigns)
    body = Template.interpolate(req1.body, assigns)

    res =
      case client.transport.request(client, method, path, body, headers, op.opts) do
        {:ok, http_res} -> Result.ok(method, path, http_res, op.expected)
        {:error, err} -> Result.error(method, path, err, op.expected)
      end

    {res2, assigns2} = Result.maybe_save_assigns(res, assigns, op.save)
    {res2, assigns2}
  end

  defp normalize_request({method, path}) do
    {method, %{path: path, body: nil}}
  end

  defp normalize_request({method, path, body}) do
    {method, %{path: path, body: body}}
  end
end
