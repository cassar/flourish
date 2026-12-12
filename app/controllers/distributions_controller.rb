class DistributionsController < ApplicationController
  before_action :set_pot

  def show
    @distribution = @pot.distributions.find_by!(number: params.expect(:id))
    @dividends = @distribution.dividends
      .includes(:member, :pay_out, :amount)
      .order(:status, :id)
    @claims = @distribution.claims.includes(:member).order(:created_at, :id)
  end
end
