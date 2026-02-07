defmodule CollectableStreamerTest do
  use ExUnit.Case
  doctest CollectableStreamer

  test "calls fun for each item as it arrives" do
    streamer = build_streamer()
    # The script prints 1, 2, 3 with a 100ms delay between each print
    System.cmd("#{__DIR__}/support/scripts/123", [], into: streamer, lines: 4096)

    {delay_1, delay_2} =
      receive do
        {:line, _1, time_1} ->
          receive do
            {:line, _2, time_2} ->
              receive do
                {:line, _3, time_3} ->
                  {time_2 - time_1, time_3 - time_2}
              end
          end
      end

    assert_in_delta delay_1, 100_000, 20_000
    assert_in_delta delay_2, 100_000, 20_000
  end

  test "trims newlines from the end of lines" do
    streamer = build_streamer()
    System.cmd("#{__DIR__}/support/scripts/123", [], into: streamer, lines: 4096)

    assert_receive {:line, "1", _}
    assert_receive {:line, "2", _}
    assert_receive {:line, "3", _}
  end

  defp build_streamer() do
    fun = fn line ->
      date_time = DateTime.utc_now()
      micro_unix = DateTime.to_unix(date_time, :microsecond)
      send(self(), {:line, line, micro_unix})
    end

    CollectableStreamer.new(fun)
  end
end
