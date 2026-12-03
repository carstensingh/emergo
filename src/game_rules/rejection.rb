require_relative "reason"
require_relative "play_type"

class Rejection
  def initialize(reason, requiredPlay = nil)
    @reason = reason
    @required_play = requiredPlay
    freeze
  end

  def getReason
    @reason
  end

  def getRequiredPlay
    @required_play
  end

  def getMessage
    case @reason
    when Reason::NOT_IN_PROGRESS
      "No game is in progress."
    when Reason::NO_SUCH_SQUARE
      "That square does not exist."
    when Reason::WRONG_PLAY
      case @required_play
      when PlayType::PLACE then "You must place a piece."
      when PlayType::MOVE then "You must move a stack."
      when PlayType::CAPTURE then "You must capture."
      else "That action does not match the required play."
      end
    when Reason::SQUARE_OCCUPIED
      "The destination square is occupied."
    when Reason::CENTRE_ON_FIRST_TURN
      "White cannot place on the centre square on the first turn."
    when Reason::GIVES_CAPTURE
      "That placement gives your opponent a new capture."
    when Reason::NOT_MOVER_S_STACK
      "The origin must contain one of your stacks."
    when Reason::NOT_ADJACENT
      "The destination must be diagonally adjacent to the origin."
    when Reason::MUST_CONTINUE
      "You must continue capturing with the same stack."
    when Reason::NOT_A_LEGAL_JUMP
      "That jump is not legal."
    else
      "The play was rejected."
    end
  end

end
