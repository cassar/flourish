# Finds the dividend in the URL, within a distribution of a garden the current member is in.
module DividendScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_garden
    before_action :set_dividend
  end

  private

  def set_dividend
    @distribution = @garden.distributions.find_by!(number: params.expect(:distribution_id))
    @dividend = @distribution.dividends.find(dividend_id)
  end

  def dividend_id
    params.expect(:dividend_id)
  end

  def dividend_path_for_redirect
    garden_distribution_dividend_path(@garden, @distribution, @dividend)
  end
end
