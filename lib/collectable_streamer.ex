defmodule CollectableStreamer do
  @moduledoc ~S"""
  A module for accessing command output line by line.

  ## Example

      iex> import ExUnit.CaptureIO
      iex> fun = fn line -> IO.puts("Received line: #{line}") end
      iex> streamer = CollectableStreamer.new(fun)
      iex> capture_io(fn -> System.cmd("echo", ["Hello, World!"], into: streamer) end)
      "Received line: Hello, World!\n"
  """

  @behaviour Collectable

  defstruct [:fun]

  def new(fun) when is_function(fun, 1) do
    %__MODULE__{fun: fun}
  end

  def into(streamer) do
    {
      streamer,
      fn
        streamer, {:cont, item} ->
          trimmed = String.replace_suffix(item, "\n", "")
          streamer.fun.(trimmed)
          streamer

        streamer, :done ->
          streamer

        _streamer, :halt ->
          :ok
      end
    }
  end

  defimpl Collectable do
    def into(streamer) do
      CollectableStreamer.into(streamer)
    end
  end
end
