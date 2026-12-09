class User < ApplicationRecord
  has_secure_password
  
  has_many :white_matches, class_name: "Match", foreign_key: :white_player_id
  has_many :black_matches, class_name: "Match", foreign_key: :black_player_id
  has_many :won_matches,   class_name: "Match", foreign_key: :winner_id

  validates :username, presence: true, uniqueness: true, length: { maximum: 20 }
end
