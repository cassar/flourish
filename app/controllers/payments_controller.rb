# The contributor confirming they've paid a dividend.
class PaymentsController < ApplicationController
  include DividendScoped

  def create
    if @distribution.contributor_id == current_member.id && @dividend.pending_payout?
      @dividend.mark_sent!
      redirect_to dividend_path_for_redirect, notice: t('controllers.payments.create.success')
    else
      redirect_to dividend_path_for_redirect, alert: t('controllers.payments.create.not_allowed')
    end
  end
end
