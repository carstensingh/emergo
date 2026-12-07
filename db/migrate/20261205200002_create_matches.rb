# frozen_string_literal: true

class CreateMatches < ActiveRecord::Migration[7.2]
  def change
    create_table :matches do |t|
      t.references :white_player, null: false, index: false, foreign_key: { to_table: :users }
      t.references :black_player, index: false, foreign_key: { to_table: :users }
      t.references :winner, foreign_key: { to_table: :users }
      t.integer :status, null: false, default: 0
      t.integer :lock_version, null: false, default: 0
      t.timestamps

      t.index %i[white_player_id status]
      t.index %i[black_player_id status]
      t.index :status

      # status: 0 waiting, 1 in_progress, 2 won, 3 abandoned
      t.check_constraint "status IN (0, 1, 2, 3)", name: "matches_status_valid"
      t.check_constraint "black_player_id IS NULL OR black_player_id <> white_player_id",
                         name: "matches_players_distinct"
      t.check_constraint "status = 0 OR black_player_id IS NOT NULL",
                         name: "matches_started_with_two_players"
      t.check_constraint "winner_id IS NULL OR winner_id = white_player_id OR winner_id = black_player_id",
                         name: "matches_winner_is_player"
      t.check_constraint "(status IN (2, 3)) = (winner_id IS NOT NULL)",
                         name: "matches_winner_iff_finished"
    end
  end
end
