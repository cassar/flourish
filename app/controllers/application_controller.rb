class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  helper_method :current_member

  protected

  def after_sign_in_path_for(_resource)
    gardens_path
  end

  def current_member
    current_user.member
  end

  def set_garden
    @garden = current_member.gardens.find(params.expect(:garden_id))
  end
end
