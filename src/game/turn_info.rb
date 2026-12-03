# frozen_string_literal: true

# A read-only look at the current turn, used by the referee. Turn includes
# this module and replaces every method with a working one; these versions
# only raise an error if Turn is missing one.

module TurnInfo
  # Returns the current turn number.
  def getNumber
    raise NotImplementedError, "TurnInfo#getNumber is not implemented"
  end

  # Returns the player whose turn it is.
  def getMover
    raise NotImplementedError, "TurnInfo#getMover is not implemented"
  end

  # Returns the player waiting for their turn.
  def getOpponent
    raise NotImplementedError, "TurnInfo#getOpponent is not implemented"
  end

  # Returns true on turn 1, when White may not place on e5.
  def isFirstOfGame
    raise NotImplementedError, "TurnInfo#isFirstOfGame is not implemented"
  end

  # Returns capture if the mover has one, place if they have pieces in hand, and
  # move otherwise.
  def getRequiredPlay
    raise NotImplementedError, "TurnInfo#getRequiredPlay is not implemented"
  end

  # Returns true once the mover has made a jump this turn.
  def hasCaptureStarted
    raise NotImplementedError, "TurnInfo#hasCaptureStarted is not implemented"
  end

  # Returns the square the capturing stack landed on, or nil before the first
  # jump.
  def getCaptureSquare
    raise NotImplementedError, "TurnInfo#getCaptureSquare is not implemented"
  end

  # Returns the jumps the capturing stack can still make, leaving out the jump
  # straight back over the square it just crossed.
  def findContinuations
    raise NotImplementedError, "TurnInfo#findContinuations is not implemented"
  end

  # Returns true after a place or move, and after a capture once the stack has
  # no jumps left.
  def isComplete
    raise NotImplementedError, "TurnInfo#isComplete is not implemented"
  end

end
