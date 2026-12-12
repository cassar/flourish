class AddClaimsAndClosingToDistributions < ActiveRecord::Migration[8.2]
  def up
    add_column :distributions, :closes_at, :datetime
    add_column :distributions, :closed_at, :datetime
    add_index :distributions, %i[closed_at closes_at]

    # Every existing distribution predates claiming and has already been settled.
    execute 'UPDATE distributions SET closes_at = created_at, closed_at = created_at'

    change_column_null :distributions, :closes_at, false

    create_table :claims do |t|
      t.references :distribution, null: false, foreign_key: true
      t.references :member, null: false, foreign_key: true
      t.timestamps
    end
    add_index :claims, %i[distribution_id member_id], unique: true
  end

  def down
    drop_table :claims
    remove_index :distributions, %i[closed_at closes_at]
    remove_column :distributions, :closed_at
    remove_column :distributions, :closes_at
  end
end
