defmodule PhoenixEcho.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/itoxiq/phoenix_echo"

  def project do
    [
      app: :phoenix_echo,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: description(),
      package: package(),
      docs: docs()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:phoenix, ">= 1.6.0"},
      {:phoenix_html, ">= 3.0.0"},
      {:jason, ">= 1.0.0"},
      {:ex_doc, "~> 0.31", only: :dev, runtime: false},
      {:phoenix_live_view, "~> 1.0", only: :test},
      {:floki, "~> 0.36", only: :test}
    ]
  end

  defp description do
    "Forward browser console logs and errors to Phoenix server logs via WebSocket"
  end

  defp package do
    [
      maintainers: ["Moritz Reisinger"],
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib priv .formatter.exs mix.exs README.md LICENSE)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"]
    ]
  end
end
