# frozen_string_literal: true

return unless defined?(RecordingStudioApi)

RecordingStudioApi.configure do |config|
  # API 1.26+ requires every API, including public, to declare the root type
  # its keys belong to. Dummy workspace roots are Workspace.
  config.root_type = "Workspace"
end
