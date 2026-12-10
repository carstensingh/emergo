# frozen_string_literal: true

require_relative "piece"

# One side of a game and the pieces that have not yet entered the board.
class Player
  def initialize(colour)
    raise ArgumentError, "colour must be Colour::WHITE or Colour::BLACK" unless [ Colour::WHITE, Colour::BLACK ].include?(colour)

    @colour = colour
    @hand = Array.new(12) { Piece.new(self) }
  end

  def getColour
    @colour
  end

  def getPiecesInHand
    @hand.size
  end

  def hasPiecesInHand
    !@hand.empty?
  end

  def takeFromHand(count)
    unless count.is_a?(Integer) && count.positive? && count <= @hand.size
      raise ArgumentError, "cannot take #{count} pieces from a hand of #{@hand.size}"
    end

    @hand.shift(count)
  end
end
