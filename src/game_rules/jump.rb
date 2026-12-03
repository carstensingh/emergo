require_relative "play"
require_relative "play_type"

class Jump < Play
  def initialize(capturing, origin, over, destination)
    @capturing = capturing
    @origin = origin
    @over = over
    @destination = destination
  end

  def executePlay
    @origin.lift
    jumped = @over.getStack
    @capturing.addPrisoner(jumped.removeTop)
    @over.lift if jumped.isEmpty
    @destination.place(@capturing)
    nil
  end

  def getPlayType
    PlayType::CAPTURE
  end

  def isPossible
    return false if @capturing.nil? || @capturing.isEmpty
    return false if @over.nil? || @over.isVacant
    return false if @over.getStack.isOwnedBy(@capturing.getOwner)

    !@destination.nil? && @destination.isVacant
  end

  def getOver
    @over
  end

  def getDestination
    @destination
  end

end
