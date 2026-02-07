defmodule CollectableStreamerTest do
  use ExUnit.Case
  doctest CollectableStreamer

  test "calls fun for each item as it arrives" do
    fun = fn line ->
      date_time = DateTime.utc_now()
      micro_unix = DateTime.to_unix(date_time, :microsecond)
      send(self(), {:line, line, micro_unix})
    end

    streamer = CollectableStreamer.new(fun)

    # The script prints 1, 2, 3 with a 100ms delay between each print
    System.cmd("#{__DIR__}/support/scripts/123", [], into: streamer)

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
end
