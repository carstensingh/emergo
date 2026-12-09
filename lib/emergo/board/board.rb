# frozen_string_literal: true

require_relative "square"
require_relative "colour"
require_relative "direction"
require_relative "player"
require_relative "stack"
require_relative "../game_rules/jump"

# The fixed 41-square Emergo board and its diagonal geometry. Board discovers
# candidate jumps; Referee remains responsible for validating game rules.
class Board
  def initialize
    @squares = {}
    build
  end

  def getSquare(name)
    return nil unless name.is_a?(String)

    @squares[name.strip.downcase]
  end

  def getSquares
    @squares.values
  end

  def findSquaresOwnedBy(player)
    getSquares.select do |square|
      !square.isVacant && square.getStack.isOwnedBy(player)
    end
  end

  def getNeighbour(square, direction)
    return nil if square.nil? || direction.nil?

    column, row = square.getCoordinate
    squareAt((column.ord + direction.getColumnStep).chr,
             row + direction.getRowStep)
  end

  def getNeighbours(square)
    return [] if square.nil?

    [ Direction::NORTHEAST, Direction::NORTHWEST,
     Direction::SOUTHEAST, Direction::SOUTHWEST ].filter_map do |direction|
      getNeighbour(square, direction)
    end
  end

  def findJumpsFrom(square)
    return [] if square.nil? || square.isVacant

    [ Direction::NORTHEAST, Direction::NORTHWEST,
     Direction::SOUTHEAST, Direction::SOUTHWEST ].filter_map do |direction|
      over = getNeighbour(square, direction)
      next if over.nil?

      destination = getNeighbour(over, direction)
      next if destination.nil?

      jump = Jump.new(square.getStack, square, over, destination)
      jump if jump.isPossible
    end
  end

  def findJump(origin, destination)
    return nil if origin.nil? || destination.nil?

    findJumpsFrom(origin).find do |jump|
      jump.getDestination.equal?(destination)
    end
  end

  private

  def build
    ("a".."i").each_with_index do |column, column_index|
      (1..9).each do |row|
        next unless (column_index + row).odd?

        square = Square.new(column, row)
        @squares[square.getName] = square
      end
    end
    nil
  end

  def squareAt(column, row)
    @squares["#{column}#{row}"]
  end
end
