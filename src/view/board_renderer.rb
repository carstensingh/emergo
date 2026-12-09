# frozen_string_literal: true

# Updated class diagram (view) and handoff Screen 2.
# Draws the 9x9 board, each Player's pieces in hand, and marks the squares the
# mover may choose. Reads the game only through the Position interface.

require_relative "../board/colour"

class BoardRenderer
  # Private instance variables; types from the design.
  # @position : Position
  # @console : Console

  # Width of the text area inside one cell (Board is 9 columns x 9 rows).
  CELL_WIDTH = 7
  COLUMNS = ("a".."i").to_a.freeze
  ROWS = (1..9).to_a.reverse.freeze

  def initialize(position, console)
    @position = position # Position
    @console = console   # Console
  end

  # displayBoard(starred : List<String>) : void
  # Squares in starred are drawn in [brackets] as the mover's choices.
  def displayBoard(starred)
    names = @position.getSquareNames
    ROWS.each do |row|
      @console.say(borderLine)
      @console.say(drawRow(row, names, starred))
    end
    @console.say(borderLine)
    @console.say(columnLetters)
    @console.say("")
    @console.say(drawHands)
    @console.say("")
  end

  private

  def drawRow(row, names, starred)
    playable = names.map { |name| name.to_s.downcase }
    marked = starred.map { |name| name.to_s.downcase }

    cells = COLUMNS.map do |column|
      name = "#{column}#{row}"
      if playable.include?(name)
        text = drawCell(name)
        text = "[#{text}]" if marked.include?(name)
        text.center(CELL_WIDTH)
      else
        " " * CELL_WIDTH
      end
    end
    "#{row} |#{cells.join('|')}|"
  end

  # "*" for an empty playable square, otherwise owner letter and cap height,
  # with "/prisoners" when there are any (for example "w2/1").
  def drawCell(square)
    owner = @position.getOwnerAt(square)
    return "*" if owner.nil?

    letter = owner == Colour::WHITE ? "w" : "b"
    text = "#{letter}#{@position.getCapHeightAt(square)}"
    prisoners = @position.getPrisonerCountAt(square)
    text += "/#{prisoners}" unless prisoners.zero?
    text
  end

  def drawHands
    "   White in hand: #{@position.getPiecesInHand(Colour::WHITE)}" \
      "      Black in hand: #{@position.getPiecesInHand(Colour::BLACK)}"
  end

  def borderLine
    "  +#{([ '-' * CELL_WIDTH ] * COLUMNS.size).join('+')}+"
  end

  def columnLetters
    "   #{COLUMNS.map { |c| c.upcase.center(CELL_WIDTH) }.join(' ')}"
  end
end
