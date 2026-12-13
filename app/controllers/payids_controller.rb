# Sets the current member's PayID, so contributors know where to send their dividends.
class PayidsController < ApplicationController
  def update
    if current_member.update(payid: params.expect(member: [:payid])[:payid])
      redirect_back_or_to gardens_path, notice: t('controllers.payids.update.success')
    else
      redirect_back_or_to gardens_path, alert: current_member.errors.full_messages.to_sentence
    end
  end
end
