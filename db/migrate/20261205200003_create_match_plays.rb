# frozen_string_literal: true

class CreateMatchPlays < ActiveRecord::Migration[7.2]
  def change
    create_table :match_plays do |t|
      t.references :match, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.integer :sequence, null: false
      t.integer :turn_number, null: false
      t.integer :play_type, null: false
      t.string :origin, limit: 2
      t.string :destination, null: false, limit: 2
      t.datetime :created_at, null: false

      t.index %i[match_id sequence], unique: true

      t.check_constraint "sequence >= 1 AND turn_number >= 1 AND turn_number <= sequence",
                         name: "match_plays_ordering_valid"
      # play_type: 0 place, 1 move, 2 capture; a place has no origin square
      t.check_constraint "play_type IN (0, 1, 2)", name: "match_plays_type_valid"
      t.check_constraint "(play_type = 0) = (origin IS NULL)", name: "match_plays_origin_iff_not_place"
      t.check_constraint square_check("destination"), name: "match_plays_destination_is_square"
      t.check_constraint "origin IS NULL OR (#{square_check('origin')})", name: "match_plays_origin_is_square"
    end
  end

  private

  # Portable across SQLite and PostgreSQL (no regex operators).
  def square_check(column)
    "length(#{column}) = 2 AND substr(#{column}, 1, 1) BETWEEN 'a' AND 'i' " \
      "AND substr(#{column}, 2, 1) BETWEEN '1' AND '9'"
  end
end
