class MatchPlay < ApplicationRecord
  belongs_to :match

  enum :play_type, { place: 0, move: 1, capture: 2 }
end
