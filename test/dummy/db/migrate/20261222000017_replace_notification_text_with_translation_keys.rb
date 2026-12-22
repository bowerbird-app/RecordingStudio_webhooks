# frozen_string_literal: true

class ReplaceNotificationTextWithTranslationKeys < ActiveRecord::Migration[8.1]
  # Pre-launch cutover. A saved title or body is finished text, not a translation
  # key, so those rows cannot be converted. This deletes every notification,
  # the deliveries that belong to them, and the replies that belong to them.
  # Preference rows stay. title and body are then replaced by title_key,
  # body_key, and params.
  def up
    execute "DELETE FROM recording_studio_notifications_replies"
    execute "DELETE FROM recording_studio_notifications_deliveries"
    execute "DELETE FROM recording_studio_notifications_notifications"

    remove_column :recording_studio_notifications_notifications, :title
    remove_column :recording_studio_notifications_notifications, :body
    add_column :recording_studio_notifications_notifications, :title_key, :string, null: false
    add_column :recording_studio_notifications_notifications, :body_key, :string
    add_column :recording_studio_notifications_notifications, :params, :jsonb, null: false, default: {}
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
