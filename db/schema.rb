# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_12_05_200003) do
  create_table "match_plays", force: :cascade do |t|
    t.integer "match_id", null: false
    t.integer "sequence", null: false
    t.integer "turn_number", null: false
    t.integer "play_type", null: false
    t.string "origin", limit: 2
    t.string "destination", limit: 2, null: false
    t.datetime "created_at", null: false
    t.index ["match_id", "sequence"], name: "index_match_plays_on_match_id_and_sequence", unique: true
    t.check_constraint "(play_type = 0) = (origin IS NULL)", name: "match_plays_origin_iff_not_place"
    t.check_constraint "length(destination) = 2 AND substr(destination, 1, 1) BETWEEN 'a' AND 'i' AND substr(destination, 2, 1) BETWEEN '1' AND '9'", name: "match_plays_destination_is_square"
    t.check_constraint "origin IS NULL OR (length(origin) = 2 AND substr(origin, 1, 1) BETWEEN 'a' AND 'i' AND substr(origin, 2, 1) BETWEEN '1' AND '9')", name: "match_plays_origin_is_square"
    t.check_constraint "play_type IN (0, 1, 2)", name: "match_plays_type_valid"
    t.check_constraint "sequence >= 1 AND turn_number >= 1 AND turn_number <= sequence", name: "match_plays_ordering_valid"
  end

  create_table "matches", force: :cascade do |t|
    t.integer "white_player_id", null: false
    t.integer "black_player_id"
    t.integer "winner_id"
    t.integer "status", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["black_player_id", "status"], name: "index_matches_on_black_player_id_and_status"
    t.index ["status"], name: "index_matches_on_status"
    t.index ["white_player_id", "status"], name: "index_matches_on_white_player_id_and_status"
    t.index ["winner_id"], name: "index_matches_on_winner_id"
    t.check_constraint "(status IN (2, 3)) = (winner_id IS NOT NULL)", name: "matches_winner_iff_finished"
    t.check_constraint "black_player_id IS NULL OR black_player_id <> white_player_id", name: "matches_players_distinct"
    t.check_constraint "status = 0 OR black_player_id IS NOT NULL", name: "matches_started_with_two_players"
    t.check_constraint "status IN (0, 1, 2, 3)", name: "matches_status_valid"
    t.check_constraint "winner_id IS NULL OR winner_id = white_player_id OR winner_id = black_player_id", name: "matches_winner_is_player"
  end

  create_table "users", force: :cascade do |t|
    t.string "username", limit: 20, null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "match_plays", "matches", on_delete: :cascade
  add_foreign_key "matches", "users", column: "black_player_id"
  add_foreign_key "matches", "users", column: "white_player_id"
  add_foreign_key "matches", "users", column: "winner_id"
end
