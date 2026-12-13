class GardensController < ApplicationController
  def index
    @member = current_member
    @gardens = @member.gardens
      .left_joins(:garden_memberships)
      .select('gardens.*, COUNT(garden_memberships.id) AS people_count')
      .group('gardens.id')
      .order(:id)
  end

  def show
    @garden = current_member.gardens.find(params.expect(:id))
    @memberships = @garden.garden_memberships.includes(:member).order(:id)
    @distributions = @garden.distributions.order(number: :desc)
  end

  def create
    garden = Garden.new
    garden.garden_memberships.build(member: current_member)
    garden.save!

    redirect_to gardens_path, notice: t('controllers.gardens.create.success')
  end
end
