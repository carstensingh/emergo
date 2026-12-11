require Rails.root.join("lib/emergo/game/game").to_s

class GameSession
  class CorruptHistory < StandardError; end

  NOT_YOUR_TURN = "It is not your turn."

  attr_reader :match

  def self.load(match)
    new(match)
  end

  def initialize(match)
    @match = match
    @last_play = nil
    rebuild
  end

  def apply(user, play_type, origin, destination)
    error = nil


    @match.with_lock do
      rebuild

      type = play_type.to_s
      origin_name = square_name(origin)
      destination_name = square_name(destination)

      if type == "place"
        origin_name = nil
      end

      turn_before_play = @game.getTurnNumber

      if @game.isInProgress && !mover?(user)
        error = NOT_YOUR_TURN
      else
        rejection = perform(type, origin_name, destination_name)

        if rejection != nil
          error = rejection.getMessage
        else
          next_sequence = @match.match_plays.size + 1
          @last_play = @match.match_plays.create!(
            sequence: next_sequence,
            turn_number: turn_before_play,
            play_type: type,
            origin: origin_name,
            destination: destination_name
            )
            save_result
        end
      end
    end

    error
  end

  def resign(user)
    error = nil

    @match.with_lock do
      rebuild

      if !@game.isInProgress
        error = "This match isn't in progress."
      elsif user == @match.white_player
        @match.update!(status: :abandoned, winner: @match.black_player)
      elsif user == @match.black_player
        @match.update!(status: :abandoned, winner: @match.white_player)
      else
        error = "You're not playing in that match."
      end
    end

    error
  end

  def mover?(user)
    if user == nil
      return false
    end
    if !@game.isInProgress
      return false
    end

    user_for(@game.getMover) == user
  end

  def colour_of(user)
    if user == @match.white_player
      return "white"
    end
    if user == @match.black_player
      return "black"
    end

    nil
  end

  def turn_number
    @game.getTurnNumber
  end

  def winner_user
    if @match.abandoned?
      return @match.winner
    end

    user_for(@game.getWinner)
  end

  def state
    mover = nil
    required_play = nil

    if @game.isInProgress
      mover = colour_name(@game.getMover)
      required_play = play_name(@game.getRequiredPlay)
    end

    winner = nil
    winning_user = winner_user
    if winning_user != nil
      winner = colour_of(winning_user)
    end

    hands = {
      white: @game.getPiecesInHand(Colour::WHITE),
      black: @game.getPiecesInHand(Colour::BLACK)
    }

    board_state = {
      status: @match.status,
      turn: @game.getTurnNumber,
      mover: mover,
      required_play: required_play,
      winner: winner,
      hands: hands,
      squares: occupied_squares,
      playable: @game.findPlayableSquares
    }
    board_state
  end

  def destinations(origin)
    @game.findValidDestinations(square_name(origin))
  end

  def last_play_message
    if @last_play == nil
      return nil
    end

    mover = nil
    if @game.isInProgress
      mover = colour_name(@game.getMover)
    end

    message = {
      sequence: @last_play.sequence,
      play_type: @last_play.play_type,
      origin: @last_play.origin,
      destination: @last_play.destination,
      mover: mover,
      status: @match.status
    }
    message
  end

  private

  def rebuild
    @game = Game.new

    if @match.waiting?
      return
    end

    @game.startGame

    saved_plays = @match.match_plays.reload

    saved_plays.each do |play|
      rejection = perform(play.play_type, play.origin, play.destination)
      if rejection != nil
        raise CorruptHistory, "match #{@match.id} play #{play.sequence}: #{rejection.getMessage}"
      end
    end

    if @match.abandoned?
      @game.quitGame
    end
  end


  def perform(type, origin_name, destination_name)
    if type == "place"
      return @game.place(destination_name)
    end
    if type == "move"
      return @game.move(origin_name, destination_name)
    end
    if type == "capture"
      return @game.jump(origin_name, destination_name)
    end

    Rejection.new(Reason::WRONG_PLAY, @game.getRequiredPlay)
  end

  def save_result
    if @game.getResult == Result::WON
      @match.update!(status: :won, winner: winner_user)
    else
      @match.touch
    end
  end

  def user_for(colour)
    if colour == Colour::WHITE
      return @match.white_player
    end
    if colour == Colour::BLACK
      return @match.black_player
    end

    nil
  end

  def colour_name(colour)
    if colour == Colour::WHITE
      return "white"
    end
    if colour == Colour::BLACK
      return "black"
    end

    nil
  end

  def play_name(play_type)
    if play_type == PlayType::PLACE
      return "place"
    end
    if play_type == PlayType::MOVE
      return "move"
    end
    if play_type == PlayType::CAPTURE
      return "capture"
    end

    nil
  end

  def square_name(text)
    name = text.to_s.strip.downcase

    if name == ""
      return nil
    end

    name
  end

  def occupied_squares
    squares = {}

    @game.getSquareNames.each do |name|
      owner = @game.getOwnerAt(name)

      if owner != nil
        squares[name] = {
          owner: colour_name(owner),
          cap: @game.getCapHeightAt(name),
          prisoners: @game.getPrisonerCountAt(name)
        }
      end
    end

    squares
  end
end
