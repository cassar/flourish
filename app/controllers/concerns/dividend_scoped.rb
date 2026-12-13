# Finds the dividend in the URL, within a distribution of a pot the current member is in.
module DividendScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_pot
    before_action :set_dividend
  end

  private

  def set_dividend
    @distribution = @pot.distributions.find_by!(number: params.expect(:distribution_id))
    @dividend = @distribution.dividends.find(dividend_id)
  end

  def dividend_id
    params.expect(:dividend_id)
  end

  def dividend_path_for_redirect
    pot_distribution_dividend_path(@pot, @distribution, @dividend)
  end
end
