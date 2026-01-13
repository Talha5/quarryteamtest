class CreateRecipients < ActiveRecord::Migration[8.0]
  def change
    create_table :recipients do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :status, null: false, default: 'queued'
      t.references :campaign, null: false, foreign_key: true

      t.timestamps
    end
  end
end
