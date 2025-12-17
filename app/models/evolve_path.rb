class EvolvePath < ApplicationRecord
  belongs_to :evolve_from, class_name: "Monster"
  belongs_to :evolve_to, class_name: "Monster"
  belongs_to :activity_genre
end
