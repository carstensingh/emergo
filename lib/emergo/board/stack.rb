# frozen_string_literal: true

# A vertical stack of pieces. The first piece is the top piece and determines
# ownership; pieces below the cap are prisoners.
class Stack
  def initialize(pieces)
    raise ArgumentError, "a stack must contain at least one piece" unless pieces.is_a?(Array) && !pieces.empty?
    raise ArgumentError, "stack cannot contain nil pieces" if pieces.any?(&:nil?)

    @pieces = pieces.dup
  end

  def getOwner
    @pieces.first&.getOwner
  end

  def isOwnedBy(player)
    !isEmpty && getOwner.equal?(player)
  end

  def getCapHeight
    owner = getOwner
    return 0 if owner.nil?

    @pieces.take_while { |piece| piece.isOwnedBy(owner) }.size
  end

  def getPrisonerCount
    @pieces.size - getCapHeight
  end

  def isEmpty
    @pieces.empty?
  end

  def removeTop
    @pieces.shift
  end

  def addPrisoner(piece)
    raise ArgumentError, "piece is required" if piece.nil?

    @pieces << piece
    nil
  end
end
