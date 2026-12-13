class GardenMembership < ApplicationRecord
  belongs_to :garden, touch: true
  belongs_to :member, touch: true

  validates :member_id, uniqueness: { scope: :garden_id }
end
