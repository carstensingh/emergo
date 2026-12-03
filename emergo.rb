# frozen_string_literal: true

# Entry point. Run from the project root:  ruby emergo.rb
# Wires the model (Game) to the view classes and opens the main menu.

require_relative "src/game/game"
require_relative "src/view/console"
require_relative "src/view/board_renderer"
require_relative "src/view/turn_prompter"
require_relative "src/view/player_view"

game = Game.new # the EmergoModel and the Position the view reads
console = Console.new
renderer = BoardRenderer.new(game, console)
prompter = TurnPrompter.new(game, renderer, console, game)
PlayerView.new(game, prompter, console).start
