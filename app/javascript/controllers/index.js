// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "./application"
import GameViewController from "./game_view_controller"

application.register("game", GameViewController)