class PotMembership < ApplicationRecord
  belongs_to :pot, touch: true
  belongs_to :member, touch: true

  validates :member_id, uniqueness: { scope: :pot_id }
end
