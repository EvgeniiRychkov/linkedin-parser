class CreateCompanies < ActiveRecord::Migration[8.0]
  def change
    create_table :companies do |t|
      t.string :name, null: false
      t.string :url, null: false
      t.timestamps
    end

    add_index :companies, [ :name, :url ], unique: true
  end
end
