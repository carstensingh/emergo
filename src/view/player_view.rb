# frozen_string_literal: true

# Updated class diagram (view) and handoff Screens 1 and 5.
# The main menu and the game loop: starts a game, runs turns until it ends,
# then shows the result.

require_relative "../board/colour"
require_relative "../game/result"

class PlayerView
  # Private instance variables; types from the design.
  # @model : EmergoModel
  # @prompter : TurnPrompter
  # @console : Console

  BANNER = <<~'BANNER'.chomp
     _____ __  __ _____ ____   ____  ___
    | ____|  \/  | ____|  _ \ / ___|/ _ \
    |  _| | |\/| |  _| | |_) | |  _| | | |
    | |___| |  | | |___|  _ <| |_| | |_| |
    |_____|_|  |_|_____|_| \_\\____|\___/
  BANNER

  def initialize(model, prompter, console)
    @model = model        #EmergoModel
    @prompter = prompter  #TurnPrompter
    @console = console    #Console
  end

  # start() : void
  def start
    loop do
      choice = chooseFromMenu
      if choice == "new game"
        playGame
      elsif choice == "quit"
        @console.say("Game Ended")
        return
      end
    end
  end

  private

  def chooseFromMenu
    @console.say BANNER
    @console.say("")
    @console.say("1. New Game")
    @console.say("3. Quit")
    loop do
      answer = @console.ask("Choose an option: ")
      return "new game" if answer == "1"
      return "quit" if answer == "3"

      @console.say("Please enter 1 or 3")
    end
  end

  def playGame
    @model.startGame
    unless @model.isInProgress
      @console.say("A new game could not be started")
      return
    end

    @prompter.playTurn while @model.isInProgress
    showResult
  end

  # Screen 5. A win means the loser has no pieces or no legal play left.
  def showResult
    winner = @model.getWinner
    return if winner.nil?

    loser = winner == Colour::WHITE ? Colour::BLACK : Colour::WHITE
    @console.say("=" * 30)
    if @model.getResult == Result::WON
      @console.say("#{colourName(loser)} has no pieces or moves left, winner is #{colourName(winner)}")
    elsif @model.getResult == Result::ABANDONED
      @console.say("#{colourName(loser)} quit, winner is #{colourName(winner)}")
    end
    @console.say("=" * 30)
  end

  def colourName(colour)
    colour == Colour::WHITE ? "White" : "Black"
  end

end  
