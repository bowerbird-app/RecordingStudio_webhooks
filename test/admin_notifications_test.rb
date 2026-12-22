# frozen_string_literal: true

require_relative "test_helper"

class AdminNotificationsTest < Minitest::Test
  def test_admin_notifications_use_notify_admin_and_screen_path
    source = File.read(File.expand_path("../lib/recording_studio_webhooks/admin_notifications.rb", __dir__))
    types = File.read(File.expand_path("../lib/recording_studio_webhooks/admin_notification_types.rb", __dir__))
    engine = File.read(File.expand_path("../lib/recording_studio_webhooks/engine.rb", __dir__))
    execute = File.read(
      File.expand_path("../app/services/recording_studio_webhooks/execute_action_attempt.rb", __dir__)
    )
    recover = File.read(
      File.expand_path("../app/services/recording_studio_webhooks/recover_action_attempts.rb", __dir__)
    )
    gemspec = File.read(File.expand_path("../recording_studio_webhooks.gemspec", __dir__))

    assert_includes source, "RecordingStudioNotifications.notify_admin"
    assert_includes types, "audience: :admin"
    assert_includes types, "scope: :root"
    assert_includes types, "category: :webhook"
    locales = File.read(File.expand_path("../config/locales/en.yml", __dir__))
    assert_includes locales, "webhook: \"Webhook\""
    assert_includes source, "RecordingStudioAdmin.screen_path"
    assert_includes source, "defined?(RecordingStudioNotifications)"
    assert_includes source, "respond_to?(:notify_admin)"
    assert_includes source, "defined?(RecordingStudioAdmin)"
    assert_includes source, "respond_to?(:screen_path)"
    assert_includes source, "requires_new: true"
    refute_includes source, "RecordingStudioAccessible.admin_root"
    refute_includes source, "actors_with_access"
    refute_includes source, "/admin/screens/"
    refute_includes gemspec, "recording_studio_admin"
    refute_includes gemspec, "recording_studio_notifications"
    assert_includes engine, "AdminNotifications.register!"
    assert_includes execute, "AdminNotifications.action_failed!"
    assert_includes execute, "AdminNotifications.action_unavailable!"
    refute_includes execute, "action_disabled"
    assert_includes recover, "AdminNotifications.stuck_retries!"
    assert_includes recover, "AdminNotifications.action_failed!"
  end

  def test_window_key_is_stable_inside_a_fifteen_minute_utc_window
    now = Time.utc(2026, 12, 22, 5, 7, 0)
    later = Time.utc(2026, 12, 22, 5, 14, 59)
    next_window = Time.utc(2026, 12, 22, 5, 15, 0)

    first = RecordingStudioWebhooks::AdminNotifications.window_key("action_failed", "demo.broken", now)
    same = RecordingStudioWebhooks::AdminNotifications.window_key("action_failed", "demo.broken", later)
    other = RecordingStudioWebhooks::AdminNotifications.window_key("action_failed", "demo.broken", next_window)

    assert_equal first, same
    refute_equal first, other
  end

  def test_missing_notifications_or_admin_paths_are_a_no_op
    refute RecordingStudioWebhooks::AdminNotifications.notifications_available?
    RecordingStudioWebhooks::AdminNotifications.register!
    RecordingStudioWebhooks::AdminNotifications.action_failed!(nil)
    RecordingStudioWebhooks::AdminNotifications.action_unavailable!(nil)
    RecordingStudioWebhooks::AdminNotifications.stuck_retries!

    url = RecordingStudioWebhooks::AdminNotifications.screen_url(status: "failed")
    if RecordingStudioWebhooks::AdminNotifications.admin_paths_available?
      assert url.nil? || url.start_with?("/")
    else
      assert_nil url
    end
  end
end
