# frozen_string_literal: true

# Handoff section 5.2. One Turn object runs every turn of a game: it checks
# each requested play with the referee, carries out the valid ones, and tells
# Game when the mover is done.

require_relative "turn_info"
require_relative "../game_rules/play_type"
require_relative "../game_rules/place"
require_relative "../game_rules/move"
require_relative "../game_rules/jump"

class Turn
  include TurnInfo

  # Stores the board and referee; no turn is open until startTurn runs.
  def initialize(board, referee)
    @board = board
    @referee = referee
    @turnNumber = 0
    @mover = nil
    @opponent = nil
    @captureRequired = false
    @play = nil
    @captureSquare = nil
    @jumpedSquare = nil
  end

  # Opens the next turn for the mover, checks whether they must capture, and
  # clears the last turn's capture state.
  def startTurn(mover, opponent)
    @turnNumber += 1
    @mover = mover
    @opponent = opponent
    @captureRequired = @referee.canCapture(mover)
    @play = nil
    @captureSquare = nil
    @jumpedSquare = nil
    nil
  end

  # Returns the current turn number.
  def getNumber
    @turnNumber
  end

  # Returns the player whose turn it is.
  def getMover
    @mover
  end

  # Returns the player waiting for their turn.
  def getOpponent
    @opponent
  end

  # Returns true on turn 1, when White may not place on e5.
  def isFirstOfGame
    @turnNumber == 1
  end

  # Returns capture if the mover has one, place if they have pieces in hand, and
  # move otherwise.
  def getRequiredPlay
    return nil if @mover.nil?
    return PlayType::CAPTURE if @captureRequired
    return PlayType::PLACE if @mover.hasPiecesInHand

    PlayType::MOVE
  end

  # Returns true once the mover has made a jump this turn.
  def hasCaptureStarted
    !@captureSquare.nil?
  end

  # Returns the square the capturing stack landed on, or nil before the first
  # jump.
  def getCaptureSquare
    @captureSquare
  end

  # Returns the jumps the capturing stack can still make, leaving out the jump
  # straight back over the square it just crossed.
  def findContinuations
    return [] if @captureSquare.nil?

    @board.findJumpsFrom(@captureSquare).reject do |jump|
      jump.getOver.equal?(@jumpedSquare)
    end
  end

  # Asks the referee to check the placement, then places one piece, or the whole
  # hand as a shadowpiece.
  def place(destination)
    rejection = @referee.validatePlace(self, destination)
    return rejection unless rejection.nil?

    @play = Place.new(@mover, @referee.getPlaceSize(self), destination)
    @play.executePlay
    nil
  end

  # Asks the referee to check the move, then slides the stack to the
  # destination.
  def move(origin, destination)
    rejection = @referee.validateMove(self, origin, destination)
    return rejection unless rejection.nil?

    @play = Move.new(origin.getStack, origin, destination)
    @play.executePlay
    nil
  end

  # Asks the referee to check the jump, makes it, and records where the stack
  # landed and what it jumped over.
  def jump(origin, destination)
    rejection = @referee.validateJump(self, origin, destination)
    return rejection unless rejection.nil?

    @play = @board.findJump(origin, destination)
    @play.executePlay
    @captureSquare = destination
    @jumpedSquare = @play.getOver
    nil
  end

  # Returns true after a place or move, and after a capture once the stack has
  # no jumps left.
  def isComplete
    return false if @play.nil?
    return findContinuations.empty? if @play.getPlayType == PlayType::CAPTURE

    true
  end

end
