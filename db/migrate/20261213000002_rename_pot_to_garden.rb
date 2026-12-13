class RenamePotToGarden < ActiveRecord::Migration[8.2]
  def change
    rename_table :pots, :gardens
    rename_table :pot_memberships, :garden_memberships

    rename_column :garden_memberships, :pot_id, :garden_id
    rename_column :contributions, :pot_id, :garden_id
    rename_column :distributions, :pot_id, :garden_id
  end
end
