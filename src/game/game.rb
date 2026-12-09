# frozen_string_literal: true

# Handoff section 5.1. Game runs a match of Emergo: it owns the board, the
# players, the referee and the turn, and the view talks to it only through
# square names, colours and counts.

require_relative "emergo_model"
require_relative "../board/position"
require_relative "../board/board"
require_relative "../board/colour"
require_relative "../board/player"
require_relative "../game_rules/referee"
require_relative "../game_rules/rejection"
require_relative "../game_rules/reason"
require_relative "turn"
require_relative "result"

class Game
  include EmergoModel
  include Position

  # Creates the board, both players with 12 pieces each, the referee and the
  # turn, with no game started yet.
  def initialize
    @board = Board.new
    @players = [ Player.new(Colour::WHITE), Player.new(Colour::BLACK) ]
    @referee = Referee.new(@board)
    @turn = Turn.new(@board, @referee)
    @result = Result::NOT_STARTED
    @winner = nil
  end

  # Starts a match with White moving first, and clears the board if a game was
  # already played.
  def startGame
    initialize unless @result == Result::NOT_STARTED
    @result = Result::IN_PROGRESS
    @turn.startTurn(@players[0], @players[1])
    nil
  end

  # Ends the game with the current mover resigning so the opponent wins, or
  # returns a Rejection if no game is running.
  def quitGame
    return Rejection.new(Reason::NOT_IN_PROGRESS) unless isInProgress

    @result = Result::ABANDONED
    @winner = @turn.getOpponent
    nil
  end

  # Returns true while a match is being played.
  def isInProgress
    @result == Result::IN_PROGRESS
  end

  # Returns whether the game is not started, in progress, won or abandoned.
  def getResult
    @result
  end

  # Returns the winner's colour, or nil if nobody has won.
  def getWinner
    @winner&.getColour
  end

  # Returns the colour of the player whose turn it is, or nil before the game
  # starts.
  def getMover
    @turn.getMover&.getColour
  end

  # Returns the current turn number, where 1 is White's first turn.
  def getTurnNumber
    @turn.getNumber
  end

  # Returns what the mover must do this turn: capture, place or move.
  def getRequiredPlay
    @turn.getRequiredPlay
  end

  # Returns how many pieces that player has not placed on the board yet.
  def getPiecesInHand(colour)
    player = getPlayer(colour)
    player.nil? ? 0 : player.getPiecesInHand
  end

  # Returns the colour that owns the stack on that square, or nil if the square
  # is empty or doesn't exist.
  def getOwnerAt(square)
    found = getSquare(square)
    return nil if found.nil? || found.isVacant

    found.getStack.getOwner.getColour
  end

  # Returns how many of the owner's pieces sit on top of the stack on that
  # square, or 0 if it's empty.
  def getCapHeightAt(square)
    found = getSquare(square)
    return 0 if found.nil? || found.isVacant

    found.getStack.getCapHeight
  end

  # Returns how many enemy pieces are trapped under the cap on that square, or 0
  # if it's empty.
  def getPrisonerCountAt(square)
    found = getSquare(square)
    return 0 if found.nil? || found.isVacant

    found.getStack.getPrisonerCount
  end

  # Returns the names of the squares the mover can pick for this turn's required
  # play.
  def findPlayableSquares
    return [] unless isInProgress

    namesOf(@referee.findPlayableSquares(@turn))
  end

  # Returns the names of the squares the stack on origin can move or jump to, or
  # where a piece can be placed.
  def findValidDestinations(origin)
    return [] unless isInProgress

    namesOf(@referee.findValidDestinations(@turn, getSquare(origin)))
  end

  # Places a piece from the mover's hand on the named square, and returns nil on
  # success or a Rejection saying why not.
  def place(destination)
    return Rejection.new(Reason::NOT_IN_PROGRESS) unless isInProgress

    square = getSquare(destination)
    return Rejection.new(Reason::NO_SUCH_SQUARE) if square.nil?

    finishPlay(@turn.place(square))
  end

  # Moves the mover's stack to an empty diagonal neighbour, and returns nil on
  # success or a Rejection.
  def move(origin, destination)
    return Rejection.new(Reason::NOT_IN_PROGRESS) unless isInProgress

    from = getSquare(origin)
    to = getSquare(destination)
    return Rejection.new(Reason::NO_SUCH_SQUARE) if from.nil? || to.nil?

    finishPlay(@turn.move(from, to))
  end

  # Jumps the mover's stack over an enemy stack to capture its top piece, and
  # keeps the turn open if the stack can jump again.
  def jump(origin, destination)
    return Rejection.new(Reason::NOT_IN_PROGRESS) unless isInProgress

    from = getSquare(origin)
    to = getSquare(destination)
    return Rejection.new(Reason::NO_SUCH_SQUARE) if from.nil? || to.nil?

    finishPlay(@turn.jump(from, to))
  end

  # Returns the names of all 41 playable squares for the board display.
  def getSquareNames
    namesOf(@board.getSquares)
  end

  private

  # Turns a name like "e5" into its Square, or nil if there's no such square.
  def getSquare(name)
    @board.getSquare(name)
  end

  # Returns the Player with the given colour.
  def getPlayer(colour)
    @players.find { |player| player.getColour.equal?(colour) }
  end

  # Turns a list of Squares into their names.
  def namesOf(squares)
    squares.map(&:getName)
  end

  # Ends the turn if the play succeeded and finished it, then passes the
  # Rejection back.
  def finishPlay(rejection)
    closeTurn if rejection.nil? && @turn.isComplete
    rejection
  end

  # Declares the mover the winner if the opponent has no legal play left, and
  # otherwise hands the turn to the opponent.
  def closeTurn
    if @referee.hasMoverWon(@turn)
      @result = Result::WON
      @winner = @turn.getMover
    else
      @turn.startTurn(@turn.getOpponent, @turn.getMover)
    end
    nil
  end
end
