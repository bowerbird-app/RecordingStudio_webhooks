# frozen_string_literal: true

class CreateAdminHomeWidgets < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_home_widgets, id: :uuid do |t|
      t.string :surface_key, null: false
      t.string :widget_key, null: false
      t.string :section_key, null: false
      t.string :screen_key
      t.string :source, null: false
      t.string :view_variant
      t.jsonb :params, null: false, default: {}

      t.timestamps
    end

    add_index :admin_home_widgets, :surface_key
  end
end
