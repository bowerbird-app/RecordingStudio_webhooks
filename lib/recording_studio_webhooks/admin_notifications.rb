# frozen_string_literal: true

module RecordingStudioWebhooks
  module AdminNotifications
    WINDOW = 15.minutes
    ACTION_ATTEMPTS_SCREEN = "action_attempts"
    ACTION_FAILED = :"recording_studio_webhooks.action_failed"
    STUCK_RETRIES = :"recording_studio_webhooks.stuck_retries"
    ACTION_UNAVAILABLE = :"recording_studio_webhooks.action_unavailable"

    module_function

    def register!
      return unless notifications_available?

      type_definitions.each { |key, definition| register_type(key, definition) }
    end

    def action_failed!(attempt, now: Time.current)
      return unless attempt&.failed?

      deliver(
        ACTION_FAILED,
        params: { action_name: attempt.action_name.to_s },
        url: screen_url(status: "failed"),
        idempotency_key: window_key("action_failed", attempt.action_name, now)
      )
    end

    def action_unavailable!(attempt, now: Time.current)
      return unless attempt&.skipped?
      return unless attempt.last_error.to_s == "action_unavailable"

      deliver(
        ACTION_UNAVAILABLE,
        params: { action_name: attempt.action_name.to_s },
        url: screen_url,
        idempotency_key: window_key("action_unavailable", attempt.action_name, now)
      )
    end

    def stuck_retries!(now: Time.current)
      isolate do
        stuck_count = stuck_count_at(now)
        next if stuck_count.zero?

        deliver(
          STUCK_RETRIES,
          params: { stuck_count: stuck_count },
          url: screen_url(stuck: "1"),
          idempotency_key: window_key("stuck_retries", "all", now)
        )
      end
    end

    def notifications_available?
      defined?(RecordingStudioNotifications) && RecordingStudioNotifications.respond_to?(:notify_admin)
    end

    def admin_paths_available?
      defined?(RecordingStudioAdmin) && RecordingStudioAdmin.respond_to?(:screen_path)
    end

    def screen_url(**query)
      return unless admin_paths_available?

      RecordingStudioAdmin.screen_path(ACTION_ATTEMPTS_SCREEN, **query)
    end

    def window_key(kind, name, now)
      window = now.utc.to_i / WINDOW.to_i
      "recording_studio_webhooks/#{kind}/#{name}/#{window}"
    end

    def stuck_count_at(now)
      ActionAttempt.due(now - Metrics::STUCK_RETRY_GRACE).where.not(next_attempt_at: nil).count
    end

    def deliver(notification_type, params:, url:, idempotency_key:)
      return unless notifications_available?

      register!
      isolate do
        RecordingStudioNotifications.notify_admin(
          notification_type: notification_type,
          idempotency_key: idempotency_key,
          params: params,
          url: url
        )
      end
    end

    def isolate(&)
      if defined?(ActiveRecord::Base) && ActiveRecord::Base.connected?
        ActiveRecord::Base.transaction(requires_new: true, &)
      else
        yield
      end
    rescue StandardError => e
      log_delivery_error(e)
      nil
    end

    def log_delivery_error(error)
      return unless defined?(Rails) && Rails.logger

      Rails.logger.error("[RecordingStudioWebhooks] admin notification failed: #{error.class}")
    end
  end
end
