class PotMembershipsController < ApplicationController
  def destroy
    membership = current_member.pot_memberships.find_by!(pot_id: params.expect(:pot_id))
    membership.destroy!

    redirect_to pots_path, notice: t('controllers.pot_memberships.destroy.success', name: membership.pot.display_name),
                           status: :see_other
  end
end
