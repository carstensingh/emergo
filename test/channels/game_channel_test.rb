require "test_helper"

class GameChannelTest < ActionCable::Channel::TestCase
  setup do
    @white = User.create!(username: "white_test", password: "secret")
    @game = Match.create!(white_player: @white)
  end

  #following a game
  test "subscribes to a game" do
    subscribe match_id: @game.id

    assert subscription.confirmed?
    assert_has_stream_for @game
  end

  #following a game but it does not exist
  test "rejects a game that does not exist" do
    subscribe match_id: -1

    assert subscription.rejected?
  end

  #play received by both players
  test "update_board_view sends the play" do

    play = { sequence: 1, play_type: "place", origin: nil, destination: "c3", mover: "black", status: "in_progress" }
    expected = play.merge(event: "update_board_view")

    assert_broadcast_on(GameChannel.broadcasting_for(@game), expected) do

      GameChannel.update_board_view(@game, play)
      
    end
  end

  #nothing is sent if theere is no play
  test "update_board_view sends nothing when play is nil" do
    assert_no_broadcasts(GameChannel.broadcasting_for(@game)) do
      GameChannel.update_board_view(@game, nil)
    end
  end

  #black joins
  test "start_game sends the status" do
    expected = { event: "start_game", status: "waiting" }

    assert_broadcast_on(GameChannel.broadcasting_for(@game), expected) do
      GameChannel.start_game(@game)
    end
  end


  #game ends and white wins
  test "end_game sends the winner colour" do
    black = User.create!(username: "black_test", password: "secret")
    @game.update!(black_player: black, status: :won, winner: @white)
    expected = { event: "end_game", status: "won", winner: "white" }

    assert_broadcast_on(GameChannel.broadcasting_for(@game), expected) do
      GameChannel.end_game(@game)
    end
  end
end