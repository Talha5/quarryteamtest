class CreateCampaigns < ActiveRecord::Migration[8.0]
  def change
    create_table :campaigns do |t|
      t.string :title, null: false
      t.string :status, null: false, default: 'pending'

      t.timestamps
    end
  end
end
