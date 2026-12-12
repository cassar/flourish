class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  helper_method :current_member

  protected

  def after_sign_in_path_for(_resource)
    pots_path
  end

  def current_member
    current_user.member
  end

  def set_pot
    @pot = current_member.pots.find(params.expect(:pot_id))
  end
end
