# A member's pot in a garden: their contributions, each a distribution.
class PotsController < ApplicationController
  before_action :set_garden

  def show
    @member = @garden.members.find(params.expect(:id))
    @pot = @garden.pot_for(@member)
    @distributions = @garden.distributions.joins(:contribution)
      .where(contributions: { member_id: @member.id }).order(number: :desc)
  end
end
