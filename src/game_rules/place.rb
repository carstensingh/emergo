require_relative "play"
require_relative "play_type"
require_relative "../board/stack"

class Place < Play

  def initialize(mover, count, destination)
    @mover = mover
    @count = count
    @destination = destination
  end

  def executePlay
    pieces = @mover.takeFromHand(@count)
    @destination.place(Stack.new(pieces))
    nil
  end

  def getPlayType
    PlayType::PLACE
  end

end
