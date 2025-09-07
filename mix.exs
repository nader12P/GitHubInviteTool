defmodule Instainvite.MixProject do
  use Mix.Project

  def project do
    [
      app: :instainvite,
      version: "0.1.22",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: releases()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {Instainvite, []},
      extra_applications: [:logger, :burrito]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
      {:burrito, "~> 1.0", runtime: false},
      {:instructor, "~> 0.1"}
    ]
  end

  def releases do
    [
      instainvite: [
        steps: [:assemble, &Burrito.wrap/1],
        burrito: [
          targets: [
            linux: [os: :linux, cpu: :x86_64]
          ]
        ]
      ]
    ]
  end
end
