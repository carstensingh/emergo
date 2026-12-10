require_relative "rejection"
require_relative "../board/direction"

class Referee
  def initialize(board)
    @board = board
  end

  def canCapture(player)
    !findCaptureOrigins(player).empty?
  end

  def canPlace(player, opponent)
    player.hasPiecesInHand && !findValidPlaceSquares(player, opponent).empty?
  end


  def canMove(player)
    !findMovableSquares(player).empty?
  end


  def hasLegalPlay(player, opponent)
    return true if canCapture(player)


    if player.hasPiecesInHand
      canPlace(player, opponent)
    else
      canMove(player)
    end
  end


  def getPlaceSize(turn)
    if turn.getOpponent.hasPiecesInHand
      1
    else
      turn.getMover.getPiecesInHand
    end
  end

  def validatePlace(turn, destination)
    rejection = requirePlay(turn, PlayType::PLACE)
    return rejection unless rejection.nil?
    return Rejection.new(Reason::SQUARE_OCCUPIED) unless destination.isVacant

    if destination.isCentre && turn.isFirstOfGame
      return Rejection.new(Reason::CENTRE_ON_FIRST_TURN)
    end
    if givesNewCapture(destination, turn.getMover, turn.getOpponent)
      return Rejection.new(Reason::GIVES_CAPTURE)
    end

    nil
  end

  def validateMove(turn, origin, destination)
    rejection = requirePlay(turn, PlayType::MOVE)
    return rejection unless rejection.nil?
    if origin.isVacant || !origin.getStack.isOwnedBy(turn.getMover)
      return Rejection.new(Reason::NOT_MOVER_S_STACK)
    end
    unless @board.getNeighbours(origin).include?(destination)
      return Rejection.new(Reason::NOT_ADJACENT)
    end
    return Rejection.new(Reason::SQUARE_OCCUPIED) unless destination.isVacant

    nil
  end

  def validateJump(turn, origin, destination)
    rejection = requirePlay(turn, PlayType::CAPTURE)
    return rejection unless rejection.nil?

    if turn.hasCaptureStarted
      unless origin.equal?(turn.getCaptureSquare)
        return Rejection.new(Reason::MUST_CONTINUE)
      end
      permitted = turn.findContinuations.any? do |jump|
        jump.getDestination.equal?(destination)
      end
      unless permitted
        return Rejection.new(Reason::NOT_A_LEGAL_JUMP)
      end
    else
      if origin.isVacant || !origin.getStack.isOwnedBy(turn.getMover)
        return Rejection.new(Reason::NOT_MOVER_S_STACK)
      end
      if @board.findJump(origin, destination).nil?
        return Rejection.new(Reason::NOT_A_LEGAL_JUMP)
      end
    end

    nil
  end

  def findPlayableSquares(turn)
    case turn.getRequiredPlay
    when PlayType::CAPTURE
      if turn.hasCaptureStarted
        [ turn.getCaptureSquare ]
      else
        findCaptureOrigins(turn.getMover)
      end
    when PlayType::PLACE
      squares = findValidPlaceSquares(turn.getMover, turn.getOpponent)
      if turn.isFirstOfGame
        squares.reject do |square|
          square.isCentre
        end
      else
        squares
      end
    when PlayType::MOVE
      findMovableSquares(turn.getMover)
    else
      []
    end
  end

  def findValidDestinations(turn, origin)
    return findPlayableSquares(turn) if turn.getRequiredPlay == PlayType::PLACE

    if turn.getRequiredPlay == PlayType::CAPTURE && turn.hasCaptureStarted
      return [] unless origin.equal?(turn.getCaptureSquare)

      return turn.findContinuations.map do |jump|
        jump.getDestination
      end
    end
    return [] if origin.nil? || origin.isVacant || !origin.getStack.isOwnedBy(turn.getMover)

    case turn.getRequiredPlay
    when PlayType::CAPTURE
      @board.findJumpsFrom(origin).map do |jump|
        jump.getDestination
      end
    when PlayType::MOVE
      findValidMoveDestinations(origin)
    else
      []
    end
  end

  def hasMoverWon(turn)
    !hasLegalPlay(turn.getOpponent, turn.getMover)
  end

  private

  def requirePlay(turn, type)
    required = turn.getRequiredPlay
    if required == type
      nil
    else
      Rejection.new(Reason::WRONG_PLAY, required)
    end
  end

  def findCaptureOrigins(player)
    @board.findSquaresOwnedBy(player).select do |square|
      !@board.findJumpsFrom(square).empty?
    end
  end

  def givesNewCapture(square, player, opponent)
    return false if canCapture(opponent)

    [ Direction::NORTHEAST, Direction::NORTHWEST,
     Direction::SOUTHEAST, Direction::SOUTHWEST ].any? do |direction|
      neighbour = @board.getNeighbour(square, direction)
      landing = @board.getNeighbour(square, direction.getOpposite)
      !neighbour.nil? && !neighbour.isVacant &&
        neighbour.getStack.isOwnedBy(opponent) && !landing.nil? && landing.isVacant
    end
  end

  def findValidPlaceSquares(player, opponent)
    return [] unless player.hasPiecesInHand

    @board.getSquares.select do |square|
      square.isVacant && !givesNewCapture(square, player, opponent)
    end
  end

  def findValidMoveDestinations(origin)
    @board.getNeighbours(origin).select do |square|
      square.isVacant
    end
  end

  def findMovableSquares(player)
    @board.findSquaresOwnedBy(player).select do |square|
      !findValidMoveDestinations(square).empty?
    end
  end
end
