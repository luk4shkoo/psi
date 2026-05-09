class CreateReporty < ActiveRecord::Migration[7.1]
  def change
    create_table :reporty do |t|
      t.integer :pocet_dorucenych,    default: 0
      t.integer :pocet_nedorucenych,  default: 0
      t.integer :meskania,            default: 0
      t.date    :za_datum
      t.references :courier, foreign_key: true, null: true
      t.timestamps
    end
  end
end
