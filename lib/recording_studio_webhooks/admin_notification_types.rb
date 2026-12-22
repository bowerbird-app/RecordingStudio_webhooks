# frozen_string_literal: true

module RecordingStudioWebhooks
  module AdminNotifications
    module_function

    def type_definitions
      {
        ACTION_FAILED => type_copy("action_failed", params: [:action_name],
                                                    sample_params: { action_name: "billing.invoice_paid" }),
        STUCK_RETRIES => type_copy("stuck_retries", params: [:stuck_count], sample_params: { stuck_count: 2 }),
        ACTION_UNAVAILABLE => type_copy("action_unavailable", params: [:action_name],
                                                              sample_params: { action_name: "billing.invoice_paid" })
      }
    end

    def type_copy(name, params:, sample_params:)
      prefix = "recording_studio.webhooks.notifications.#{name}"
      {
        label_key: "#{prefix}.label",
        description_key: "#{prefix}.description",
        title_key: "#{prefix}.title",
        body_key: "#{prefix}.body",
        trigger_key: "#{prefix}.trigger",
        params: params,
        sample_params: sample_params
      }
    end

    def register_type(key, definition)
      return if RecordingStudioNotifications.notification_types.registered?(key)

      RecordingStudioNotifications.register_notification_type(
        key,
        **definition,
        audience: :admin,
        scope: :root,
        category: :webhook,
        default_channels: [:in_app],
        available_channels: [:in_app]
      )
    end
  end
end
