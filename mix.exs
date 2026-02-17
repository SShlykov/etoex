defmodule Etoex.MixProject do
  use Mix.Project

  @source_url "https://github.com/<ORG>/<REPO>"
  @version "0.1.0"

  def project do
    [
      app: :etoex,
      version: @version,
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: description(),
      package: package(),
      docs: docs(),
      source_url: @source_url,
      homepage_url: @source_url,
      preferred_cli_env: [docs: :dev]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp description do
    "HTTP operation runner with <VAR> interpolation, assigns extraction and pluggable auth/transport."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib mix.exs README.md LICENSE CHANGELOG.md)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "CHANGELOG.md"],
      source_ref: "v#{@version}",
      formatters: ["html"]
    ]
  end

  defp deps do
    [
      {:tesla, "~> 1.16"},
      {:hackney, "~> 1.21"},
      {:jason, "~> 1.4"},
      {:kino, "~> 0.12", optional: true},
      {:ex_doc, "~> 0.35", only: :dev, runtime: false},
      {:earmark_parser, "~> 1.4", only: :dev, runtime: false}
    ]
  end
end
