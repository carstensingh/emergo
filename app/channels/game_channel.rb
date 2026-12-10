class GameChannel < ApplicationCable::Channel
  # browser requests to follow a game
  def subscribed
    game = Match.find_by(id: params[:match_id])

    if game == nil
      # game does not exist
      reject
    else
      stream_for game
    end
  end

  # browser leaves
  def unsubscribed
    stop_all_streams
  end

  # updates the board view
  def self.update_board_view(game, play)
    if play == nil
      return
    end

    message = play.merge(event: "update_board_view")
    broadcast_to(game, message)
  end

  # beginning a game
  def self.start_game(game)
    message = { event: "start_game", status: game.status }
    broadcast_to(game, message)
  end

  # ending a game
  def self.end_game(game)
    winner = nil

    if game.winner != nil
      if game.winner == game.white_player
        winner = "white"
      else
        winner = "black"
      end
    end

    message = { event: "end_game", status: game.status, winner: winner }
    broadcast_to(game, message)
  end
end
