class Match < ApplicationRecord
  belongs_to :white_player, class_name: "User"
  belongs_to :black_player, class_name: "User", optional: true
  belongs_to :winner, class_name: "User", optional: true

  has_many :match_plays, -> { order(:sequence) }, dependent: :delete_all

  enum :status, { waiting: 0, in_progress: 1, won: 2, abandoned: 3 }
end
