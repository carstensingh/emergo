# frozen_string_literal: true

# Updated class diagram (view) and handoff Screens 3 and 4.
# Runs one turn: shows the board, prompts for the required play, sends it to
# the model and reports any Rejection.

require_relative "../board/colour"
require_relative "../game_rules/play_type"

class TurnPrompter
  # Private instance variables; types from the design.
  # @model : EmergoModel
  # @renderer : BoardRenderer
  # @console : Console
  SQUARE_PROMPT = "Enter square (e.g C5): "
  DESTINATION_PROMPT = "Enter destination square (e.g. E7): "

  def initialize(model, renderer, console, position)
    @model = model       # EmergoModel
    @renderer = renderer # BoardRenderer
    @console = console   # Console
    @position = position # Position
  end

  # playTurn() : void
  # Runs the mover's Turn and returns when the Turn is completed or the
  # Player quits.
  def playTurn
    required = @model.getRequiredPlay
    case required
    when PlayType::PLACE then placePiece
    when PlayType::MOVE then moveStack
    when PlayType::CAPTURE then captureWith
    else raise ArgumentError, "unknown required play: #{required.inspect}"
    end

    # Show the final Board before the result when the Game has ended.
    @renderer.displayBoard([]) unless @model.isInProgress
  end

  private

  # showHeader() : void
  # Prints the top of Screen 3, for example "**White to move".
  def showHeader
    name = @position.getMover == Colour::WHITE ? "White" : "Black"
    @console.say("** #{name} to move")
  end

  # chooseSquare(question : String, allowed : List<String>) : String
  # Asks the Player to select one Square. Returns the Square name, or nil
  # if the Player quit the Game.
  def chooseSquare(question, allowed)
    loop do
      answer = @console.askSquare(question, allowed)
      if answer == "q"
        return nil if quit
      else
        return answer
      end
    end
  end

  # placePiece() : void
  # Lets the mover place a Piece or a shadowpiece when required by the Model.
  def placePiece
    squares = @model.findPlayableSquares
    @renderer.displayBoard(squares)
    loop do
      showHeader
      @console.say(shadowpiece? ? "# Place shadowpiece" : "# Place a piece")
      destination = chooseSquare(SQUARE_PROMPT, squares)
      return if destination.nil?

      rejection = @model.place(destination)
      return if rejection.nil?

      report(rejection)
    end
  end

  # moveStack() : void
  # Lets the mover select one of their Stacks and move it to a valid
  # destination Square.
  def moveStack
    squares = @model.findPlayableSquares
    @renderer.displayBoard(squares)
    loop do
      showHeader
      @console.say("# Move a piece")
      origin = chooseSquare(SQUARE_PROMPT, squares)
      return if origin.nil?

      destinations = @model.findValidDestinations(origin)
      if destinations.empty?
        # Guard (not in the design): nothing to choose, so ask for an origin again.
        @console.say("No valid destination from #{origin.upcase}")
        next
      end

      destination = chooseSquare(DESTINATION_PROMPT, destinations)
      return if destination.nil?

      rejection = @model.move(origin, destination)
      return if rejection.nil?

      report(rejection)
    end
  end

  # captureWith() : void
  # Lets the mover capture an opponent's Piece, including every Jump
  # required during a multiple Capture.
  def captureWith
    squares = @model.findPlayableSquares
    @renderer.displayBoard(squares)
    showHeader
    @console.say("# Capture required")
    origin = chooseSquare(SQUARE_PROMPT, squares)
    return if origin.nil?

    loop do
      destinations = @model.findValidDestinations(origin)
      if destinations.empty?
        # Guard (not in the design): nothing to choose, so pick an origin again
        # from the model's current list.
        @console.say("No valid destination from #{origin.upcase}")
        squares = @model.findPlayableSquares
        origin = chooseSquare(SQUARE_PROMPT, squares)
        return if origin.nil?

        next
      end

      destination = chooseSquare(DESTINATION_PROMPT, destinations)
      return if destination.nil?

      rejection = @model.jump(origin, destination)
      if rejection
        report(rejection)
        next
      end

      # The same Stack must keep jumping while the Game goes on and the
      # destination is still a playable Square.
      return unless @model.isInProgress

      playable = @model.findPlayableSquares
      return unless playable.map { |s| s.to_s.downcase }.include?(destination)

      # Addition to the design: redraw so the Player sees the result of the
      # Jump before choosing the next one.
      @renderer.displayBoard(playable)
      @console.say("You must continue capturing with the stack on #{destination.upcase}")
      origin = destination
    end
  end

  # quit() : boolean
  # Confirms that the Player wants to leave the Game. Returns true only if
  # the Game ended.
  def quit
    answer = @console.ask("Are you sure you want to quit? (y/n): ")
    return false unless answer.downcase == "y"

    rejection = @model.quitGame
    if rejection
      report(rejection)
      return false
    end
    true
  end

  # True when this place will enter the mover's whole hand as one stack:
  # the opponent has no pieces left in hand and the mover has more than one.
  def shadowpiece?
    mover = @position.getMover
    opponent = mover == Colour::WHITE ? Colour::BLACK : Colour::WHITE
    @position.getPiecesInHand(opponent).zero? && @position.getPiecesInHand(mover) > 1
  end

  # report(rejection : Rejection) : void
  # Displays the reason a Play was rejected by the Model (Screen 4).
  def report(rejection)
    @console.say(rejection.getMessage)
  end

end
