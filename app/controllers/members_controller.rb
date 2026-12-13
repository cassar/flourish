class MembersController < ApplicationController
  before_action :set_garden

  def show
    @membership = @garden.garden_memberships.find_by!(member_id: params.expect(:id))
    @member = @membership.member
    @pot = @garden.pot_for(@member)
    load_activity
  end

  private

  def load_activity
    @contributions = @member.contributions.where(garden: @garden).includes(:distribution).order(created_at: :desc)
    @dividends = @member.dividends.in_garden(@garden).includes(:pay_out, amount: :distribution).order(created_at: :desc)
  end
end
