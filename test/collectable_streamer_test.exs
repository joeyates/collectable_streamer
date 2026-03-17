defmodule CollectableStreamerTest do
  use ExUnit.Case, async: false

  doctest CollectableStreamer

  test "calls fun for each item as it arrives" do
    streamer = build_streamer()
    # The script prints 1, 2, 3 with a 100ms delay after each print
    System.shell("#{__DIR__}/support/scripts/123", into: streamer)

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

  test "passes each line to the supplied function" do
    streamer = build_streamer()
    System.shell("#{__DIR__}/support/scripts/123", into: streamer)

    assert_receive {:line, "1\n", _}
    assert_receive {:line, "2\n", _}
    assert_receive {:line, "3\n", _}
  end

  test "collects lines into buffer by default" do
    streamer = build_streamer()
    {updated, 0} = System.shell("#{__DIR__}/support/scripts/123", into: streamer)

    assert_receive {:line, _1, _}
    assert_receive {:line, _2, _}
    assert_receive {:line, _3, _}

    assert updated.buffer == ["1\n", "2\n", "3\n"]
  end

  test "'collect' defaults to 'true'" do
    streamer = %CollectableStreamer{fun: fn _ -> :ok end}

    assert streamer.collect == true
  end

  test "does not collect lines into buffer when collect: false" do
    streamer = build_streamer(collect: false)
    {updated, _exit_code} = System.shell("#{__DIR__}/support/scripts/123", into: streamer)

    assert_receive {:line, _1, _}
    assert_receive {:line, _2, _}
    assert_receive {:line, _3, _}

    assert updated.buffer == []
  end

  test "implements String.Chars" do
    streamer = build_streamer()

    {updated, _exit_code} = System.shell("#{__DIR__}/support/scripts/123", into: streamer)

    assert_receive {:line, _1, _}
    assert_receive {:line, _2, _}
    assert_receive {:line, _3, _}

    assert to_string(updated) == "1\n2\n3\n"
  end

  defp build_streamer(opts \\ []) do
    fun = fn line ->
      date_time = DateTime.utc_now()
      micro_unix = DateTime.to_unix(date_time, :microsecond)
      send(self(), {:line, line, micro_unix})
    end

    collect = Keyword.get(opts, :collect, true)
    CollectableStreamer.new(fun, collect: collect)
  end
end
