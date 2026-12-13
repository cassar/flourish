class AddPayidToMembers < ActiveRecord::Migration[8.2]
  def change
    add_column :members, :payid, :string, limit: 1024
  end
end
