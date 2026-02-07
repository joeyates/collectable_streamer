defmodule CollectableStreamerTest do
  use ExUnit.Case
  doctest CollectableStreamer

  test "calls fun for each item as it arrives" do
    import ExUnit.CaptureIO

    fun = fn line ->
      date_time = DateTime.utc_now()
      micro_unix = DateTime.to_unix(date_time, :microsecond)
      IO.puts("#{line}:#{micro_unix}")
    end

    streamer = CollectableStreamer.new(fun)

    # The script prints 1, 2, 3 with a 100ms delay between each print
    output =
      capture_io(fn ->
        System.cmd("#{__DIR__}/support/scripts/123", [], into: streamer)
      end)

    [delay_1, delay_2] =
      output
      |> String.split("\n", trim: true)
      |> Enum.reduce({[], nil}, fn line, {acc, previous} ->
        [_, timestamp] = String.split(line, ":")
        time = String.to_integer(timestamp)

        if previous do
          diff = time - previous
          {[diff | acc], time}
        else
          {acc, time}
        end
      end)
      |> elem(0)
      |> Enum.reverse()

    assert_in_delta delay_1, 100_000, 2_000
    assert_in_delta delay_2, 100_000, 2_000
  end
end
