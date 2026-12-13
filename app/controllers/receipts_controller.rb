# The recipient confirming a dividend reached them.
class ReceiptsController < ApplicationController
  include DividendScoped

  def create
    if @dividend.member_id == current_member.id && @dividend.sent?
      @dividend.paid_out!
      redirect_to dividend_path_for_redirect, notice: t('controllers.receipts.create.success')
    else
      redirect_to dividend_path_for_redirect, alert: t('controllers.receipts.create.not_allowed')
    end
  end
end
