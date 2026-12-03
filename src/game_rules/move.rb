require_relative "play"
require_relative "play_type"

class Move < Play
  def initialize(stack, origin, destination)
    @stack = stack
    @origin = origin
    @destination = destination
  end

  def executePlay
    @origin.lift
    @destination.place(@stack)
    nil
  end

  def getPlayType
    PlayType::MOVE
  end

end
