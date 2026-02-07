defmodule CollectableStreamerTest do
  use ExUnit.Case
  doctest CollectableStreamer

  test "calls the callback for each item as it arrives" do
    import ExUnit.CaptureIO

    callback = fn line ->
      date_time = DateTime.utc_now()
      micro_unix = DateTime.to_unix(date_time, :microsecond)
      IO.puts("#{line}:#{micro_unix}")
    end

    streamer = CollectableStreamer.new(callback)

    # The script prints 1, 2, 3 with a 100ms delay between each print
    output =
      capture_io(fn ->
        System.cmd("#{__DIR__}/support/scripts/123", [], into: streamer)
      end)

    lines = String.split(output, "\n", trim: true)

    {[delay_1, delay_2], _last} =
      Enum.reduce(lines, {[], nil}, fn line, {acc, previous} ->
        [_, timestamp] = String.split(line, ":")
        time = String.to_integer(timestamp)

        if previous do
          diff = time - previous
          {[diff | acc], time}
        else
          {acc, time}
        end
      end)

    assert_in_delta delay_1, 100_000, 2_000
    assert_in_delta delay_2, 100_000, 2_000
  end
end
