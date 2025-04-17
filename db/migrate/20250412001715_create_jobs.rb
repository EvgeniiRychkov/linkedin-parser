class CreateJobs < ActiveRecord::Migration[8.0]
  def change
    create_table :jobs do |t|
      t.string :title, null: false
      t.text :description_html
      t.text :description
      t.string :status
      t.string :url, null: false
      t.boolean :easy_apply, default: false
      t.integer :keyword_count, default: 0
      t.references :company, null: false, foreign_key: true
      t.timestamps
    end
  end
end
