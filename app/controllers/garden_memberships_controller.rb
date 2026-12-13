class GardenMembershipsController < ApplicationController
  def destroy
    membership = current_member.garden_memberships.find_by!(garden_id: params.expect(:garden_id))
    membership.destroy!

    notice = t('controllers.garden_memberships.destroy.success', name: membership.garden.display_name)
    redirect_to gardens_path, notice:, status: :see_other
  end
end
