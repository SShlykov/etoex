defmodule Etoex.Template do
  @var_re ~r/<([A-Z0-9_]+)>/

  def normalize_assigns(nil), do: %{}

  def normalize_assigns(%{} = m) do
    Enum.into(m, %{}, fn {k, v} -> {to_string(k), v} end)
  end

  def normalize_assigns(_), do: %{}

  def interpolate(term, assigns) when is_binary(term) do
    assigns = normalize_assigns(assigns)

    Regex.replace(@var_re, term, fn _m, var ->
      Map.get(assigns, var, "<#{var}>")
    end)
  end

  def interpolate(%{} = map, assigns) do
    Enum.into(map, %{}, fn {k, v} -> {k, interpolate(v, assigns)} end)
  end

  def interpolate(list, assigns) when is_list(list) do
    Enum.map(list, &interpolate(&1, assigns))
  end

  def interpolate({:form, params}, assigns) when is_map(params) or is_list(params) do
    {:form, interpolate(params, assigns)}
  end

  def interpolate(other, _assigns), do: other
end
