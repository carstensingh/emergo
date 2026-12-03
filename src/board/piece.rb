# frozen_string_literal: true

# One game piece, permanently owned by the Player who created it.
class Piece
  def initialize(owner)
    raise ArgumentError, "owner is required" if owner.nil?

    @owner = owner
  end

  def getOwner
    @owner
  end

  def isOwnedBy(player)
    @owner.equal?(player)
  end
end
