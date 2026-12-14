class Garden < ApplicationRecord
  has_many :garden_memberships, dependent: :destroy
  has_many :members, through: :garden_memberships
  has_many :distributions, dependent: :nullify
  has_many :contributions, dependent: :nullify

  broadcasts_refreshes

  # Each member's pot of contributions, with its bees and flowers (see Garden::Pots).
  def pots
    Pots.new(self).to_a
  end

  def pot_for(member)
    pots.find { |pot| pot.member == member }
  end

  def distribution_by_number!(number)
    distributions.find_by!(number:)
  end

  # Deliberately ignores the unused `name` column ahead of the pending redesign.
  def display_name
    "Garden #{id}"
  end
end
