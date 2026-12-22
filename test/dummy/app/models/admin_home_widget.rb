# frozen_string_literal: true

class AdminHomeWidget < ApplicationRecord
  include RecordingStudio::Recordable

  recording_studio_recordable label: "Home widget", root: false, allowed_parent_types: ["AdminRoot"]
end
