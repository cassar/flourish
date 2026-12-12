class ClaimsController < ApplicationController
  before_action :set_pot
  before_action :set_distribution

  def create
    claim = @distribution.claims.new(member: current_member)

    if claim.save
      redirect_to pot_distribution_path(@pot, @distribution), notice: t('controllers.claims.create.success')
    else
      redirect_to pot_distribution_path(@pot, @distribution), alert: claim.errors.full_messages.to_sentence
    end
  end

  def destroy
    if @distribution.open?
      @distribution.claims.where(member: current_member).destroy_all
      redirect_to pot_distribution_path(@pot, @distribution), notice: t('controllers.claims.destroy.success')
    else
      redirect_to pot_distribution_path(@pot, @distribution), alert: t('controllers.claims.destroy.closed')
    end
  end

  private

  def set_distribution
    @distribution = @pot.distributions.find_by!(number: params.expect(:distribution_id))
  end
end
