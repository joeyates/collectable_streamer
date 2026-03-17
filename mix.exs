defmodule CollectableStreamer.MixProject do
  use Mix.Project

  @version "0.2.0"

  def project() do
    [
      app: :collectable_streamer,
      version: @version,
      elixir: "~> 1.18",
      description: "A module for accessing command output line by line.",
      deps: deps(),
      docs: docs(),
      elixirc_paths: elixirc_paths(Mix.env()),
      package: package()
    ]
  end

  def application() do
    []
  end

  defp deps() do
    [
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end

  defp docs() do
    [
      source_ref: "v#{@version}",
      main: "readme",
      extras: extras()
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp extras() do
    [
      "README.md"
    ]
  end

  defp package() do
    %{
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/joeyates/collectable_streamer"
      },
      maintainers: ["Joe Yates"]
    }
  end
end
