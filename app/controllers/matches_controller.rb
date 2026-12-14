class MatchesController < ApplicationController
  # Load the match from the URL's :id before the actions that need one.
  before_action :set_match, only: %i[show join resign]
  # Only the two players in a match may resign.
  before_action :require_player, only: %i[resign]

  # GET /matches - the lobby: matches waiting for a second player, and your own.
  def index
    @open_matches = Match.waiting.where.not(white_player: current_user)
    @my_matches = Match.where(white_player: current_user)
                       .or(Match.where(black_player: current_user))
                       .order(updated_at: :desc)
    @matches = Match.all
  end

  # POST /matches - starts a new match with you as White, waiting for Black.
  # status defaults to 0 (waiting) in the migration, so it isn't set here.
  def create
    match = Match.create!(white_player: current_user)
    redirect_to match_path(match)
  end

  # GET /matches/:id - the match page.
  # A waiting match has no game yet, so the board is only built once it starts.
  # GameSession.load rebuilds the game by replaying the match's saved plays.
  def show
    unless @match.waiting?
      @game_session = GameSession.load(@match)
      @game_state = @game_session.state

      @valid_destinations = {}

      @game_state[:playable].each do |origin|
        @valid_destinations[origin] = @game_session.destinations(origin)
      end
    end
  end

  # POST /matches/:id/join - you become Black and the game begins.
  def join
    if !@match.waiting? || @match.white_player == current_user
      return redirect_to(matches_path, alert: "You can't join that match.")
    end

    @match.update!(black_player: current_user, status: :in_progress)
    GameChannel.start_game(@match) # tells White that Black arrived
    redirect_to match_path(@match)
  rescue ActiveRecord::StaleObjectError
    # Two people pressed Join at the same moment; the second one lands here.
    redirect_to matches_path, alert: "Someone else joined that match first."
  end

  # POST /matches/:id/resign - you give up and your opponent wins.
  # Handled here instead of with Game#quitGame, because quitGame always makes the
  # player whose turn it is resign, and on the web either player may resign.
  def resign
    unless @match.in_progress?
      return redirect_to(match_path(@match), alert: "This match isn't in progress.")
    end

    @match.update!(status: :abandoned, winner: opponent_of(current_user))
    GameChannel.end_game(@match) # tells both players the game is over
    redirect_to match_path(@match)
  rescue ActiveRecord::StaleObjectError
    redirect_to match_path(@match), alert: "The match just changed. Please try again."
  end

  private

  def set_match
    @match = Match.find(params[:id])
  end

  def require_player
    return if player?(current_user)

    redirect_to matches_path, alert: "You're not playing in that match."
  end

  def player?(user)
    user == @match.white_player || user == @match.black_player
  end

  # The other player in this match.
  def opponent_of(user)
    user == @match.white_player ? @match.black_player : @match.white_player
  end
end
