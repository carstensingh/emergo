# Emergo on Rails
## CIS*3260 F26, Group 8, Milestone 4

### Deployment
Deployed onto http://cis3260.socs.uoguelph.ca:36080/

### Design Used
This system builds on our own M3 design for Emergo that Group 10 implemented. Group 10's implementation is the base for the game logic.

### Application Model Location
The game logic is in `lib/emergo/:`
- `lib/emergo/board` : Board, Square, Stack, Piece, Player, Colour, Direction and Position
- `lib/emergo/game` : Game, Turn, TurnInfo, EmergoModel, Result
- `lib/emergo/game_rules` : Referee, Rejection, Reason, Play, Place, Move, Jump, and PlayType

`app/models/game_session.rb` connects the game logic to Rails.
Matches Controller and Match Plays Contrller call Game Session, never the Game directly.

### Our code
 
We used AI as assistance in writing the code. Each persons use of it differed.

We split it up the in the following way:

| Team member | Role | Code on `main` |
| --- | --- | --- |
| Muhammad Ali | A: data model | Migrations for `users`, `matches`, and `match_plays` (`db/migrate/`) |
| Arseny Matveev | B: routing | Rails app setup and scaffolding, `config/routes.rb`, and route changes to the controllers and match views |
| Ifezue Chikaima | C: controllers | `ApplicationController` login check, `SessionsController`, `UsersController`, `MatchesController`, and `MatchPlaysController` |
| Carsten Singh | D: game logic | M3 game logic moved into `lib/emergo/`, and `GameSession` (`app/models/game_session.rb`), including the resign rule |
| Sukhman Kaur | E: real time | `GameChannel` (`app/channels/game_channel.rb`), the Action Cable connection, `game_view_controller.js`, and the board refresh fix |
| Umme Aymann | F: use cases and views | Wrote the updated use cases and use case diagram for the web system, and worked on the Rails views and UI styling throughout the application. |

`GameSession` (`app/models/game_session.rb`) is an adapter between the Rails models and `Game`. It does the following:
 
- Rebuilds a `Game` for a `Match` by replaying its saved `MatchPlay` rows in order.
- Checks that the user is the player whose turn it is, applies a place, move, or capture through `Game`, and saves it as a new `MatchPlay`.
- Records the winner on the `Match` when a play ends the game.
- Returns the board state and the last play for the views and real-time updates.
 
`GameSession` also adds one rule that differs from M3: either player can resign at any time, and the player who resigns loses. In M3, `Game#quitGame` always ends the game as a loss for the player whose turn it is.
 


### Implementation team's code

The classes in `lib/emergo/` are Group 10's M3 code for our design, copied without changes apart from whitespace fixes for RuboCop. The M3 console view classes (`PlayerView`, `TurnPrompter`, `BoardRenderer`, and `Console`) are replaced by the Rails views and controllers.


### Changes between models

With resigning, in M3, Game.quitGame() ends the game as a loss for the player whose turn it is. In M4, either player can resign at any time and the player who resigns loses.
