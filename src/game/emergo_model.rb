# frozen_string_literal: true

# The requests and questions the view sends to the game. Game includes this
# module and replaces every method with a working one; these versions only
# raise an error if Game is missing one.

module EmergoModel
  # Starts a match with White moving first, and clears the board if a game was
  # already played.
  def startGame
    raise NotImplementedError, "EmergoModel#startGame is not implemented"
  end

  # Ends the game with the current mover resigning so the opponent wins, or
  # returns a Rejection if no game is running.
  def quitGame
    raise NotImplementedError, "EmergoModel#quitGame is not implemented"
  end

  # Returns true while a match is being played.
  def isInProgress
    raise NotImplementedError, "EmergoModel#isInProgress is not implemented"
  end

  # Returns whether the game is not started, in progress, won or abandoned.
  def getResult
    raise NotImplementedError, "EmergoModel#getResult is not implemented"
  end

  # Returns what the mover must do this turn: capture, place or move.
  def getRequiredPlay
    raise NotImplementedError, "EmergoModel#getRequiredPlay is not implemented"
  end

  # Returns the winner's colour, or nil if nobody has won.
  def getWinner
    raise NotImplementedError, "EmergoModel#getWinner is not implemented"
  end

  # Returns the names of the squares the mover can pick for this turn's required
  # play.
  def findPlayableSquares
    raise NotImplementedError, "EmergoModel#findPlayableSquares is not implemented"
  end

  # Returns the names of the squares the stack on origin can move or jump to, or
  # where a piece can be placed.
  def findValidDestinations(origin)
    raise NotImplementedError, "EmergoModel#findValidDestinations is not implemented"
  end

  # Places a piece from the mover's hand on the named square, and returns nil on
  # success or a Rejection saying why not.
  def place(destination)
    raise NotImplementedError, "EmergoModel#place is not implemented"
  end

  # Moves the mover's stack to an empty diagonal neighbour, and returns nil on
  # success or a Rejection.
  def move(origin, destination)
    raise NotImplementedError, "EmergoModel#move is not implemented"
  end

  # Jumps the mover's stack over an enemy stack to capture its top piece, and
  # keeps the turn open if the stack can jump again.
  def jump(origin, destination)
    raise NotImplementedError, "EmergoModel#jump is not implemented"
  end

end
