# frozen_string_literal: true

class AddPurgeAtToRecordingStudioRecordings < ActiveRecord::Migration[8.1]
  INDEX_NAME = "idx_rs_recordings_due_purge_at"

  def up
    return unless table_exists?(:recording_studio_recordings)
    return if column_exists?(:recording_studio_recordings, :purge_at)

    add_column :recording_studio_recordings, :purge_at, :datetime
    add_index :recording_studio_recordings, :purge_at, name: INDEX_NAME, where: "trashed_at IS NOT NULL"
  end

  def down
    return unless table_exists?(:recording_studio_recordings)

    if index_exists?(:recording_studio_recordings, :purge_at, name: INDEX_NAME)
      remove_index :recording_studio_recordings, name: INDEX_NAME
    end
    return unless column_exists?(:recording_studio_recordings, :purge_at)

    remove_column :recording_studio_recordings, :purge_at
  end
end
