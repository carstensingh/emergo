class MatchPlaysController < ApplicationController
  PLAY_TYPES = %w[place move capture].freeze

  # Load the match from the URL's :match_id before every action.
  before_action :set_match
  # Only the two players in a match may make a play.
  before_action :require_player

  # POST /matches/:match_id/plays - the player whose turn it is makes a play.
  # Expects play_type ("place", "move" or "capture"), origin and destination
  # (squares like "e5"; origin is ignored for a place).
  # GameSession#apply checks the turn and the rules and saves the play itself.
  def create
    unless PLAY_TYPES.include?(params[:play_type])
      return redirect_to(match_path(@match), alert: "That isn't a valid kind of play.")
    end

    game_session = GameSession.load(@match)
    error = game_session.apply(current_user, params[:play_type], params[:origin], params[:destination])

    if error
      redirect_to match_path(@match), alert: error
    else
      # Both players see the new board; a winning play also ends the game.
      GameChannel.update_board_view(@match, game_session.last_play_message)
      GameChannel.end_game(@match) if game_session.state[:status] == "won"
      redirect_to match_path(@match)
    end
  rescue GameSession::CorruptHistory
    redirect_to match_path(@match), alert: "This match's history couldn't be loaded."
  rescue ActiveRecord::StaleObjectError
    redirect_to match_path(@match), alert: "The match just changed. Please try again."
  end

  private

  # The URL is /matches/:match_id/plays, so the id is params[:match_id], not params[:id].
  def set_match
    @match = Match.find(params[:match_id])
  end

  def require_player
    return if current_user == @match.white_player || current_user == @match.black_player

    redirect_to matches_path, alert: "You're not playing in that match."
  end
end
