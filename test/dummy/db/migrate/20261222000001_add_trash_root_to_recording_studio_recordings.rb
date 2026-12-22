# frozen_string_literal: true

class AddTrashRootToRecordingStudioRecordings < ActiveRecord::Migration[8.1]
  INDEX_NAME = "idx_rs_recordings_trashed_at_trash_root"

  def up
    return unless table_exists?(:recording_studio_recordings)
    return if column_exists?(:recording_studio_recordings, :trash_root)

    add_column :recording_studio_recordings, :trash_root, :boolean, default: false, null: false
    add_index :recording_studio_recordings, %i[trashed_at trash_root], name: INDEX_NAME
  end

  def down
    return unless table_exists?(:recording_studio_recordings)

    if index_exists?(:recording_studio_recordings, %i[trashed_at trash_root], name: INDEX_NAME)
      remove_index :recording_studio_recordings, name: INDEX_NAME
    end
    return unless column_exists?(:recording_studio_recordings, :trash_root)

    remove_column :recording_studio_recordings, :trash_root
  end
end
