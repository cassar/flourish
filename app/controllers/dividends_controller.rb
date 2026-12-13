class DividendsController < ApplicationController
  include DividendScoped

  def show
    @contributor = @distribution.contribution&.member
  end

  private

  def dividend_id
    params.expect(:id)
  end
end
