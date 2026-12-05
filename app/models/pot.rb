class Pot < ApplicationRecord
  has_many :pot_memberships, dependent: :destroy
  has_many :members, through: :pot_memberships
  has_many :distributions, dependent: :nullify
  has_many :contributions, dependent: :nullify

  broadcasts_refreshes

  # Deliberately ignores the unused `name` column ahead of the pending redesign.
  def display_name
    "Pot #{id}"
  end
end
