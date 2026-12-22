# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"
require_relative "../support/webhook_admin_examples"

class AdminNotificationsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include WebhookAdminExamples

  setup do
    setup_webhook_admin!
    sign_in @user
    RecordingStudioWebhooks::AdminNotifications.register!
    @notices = []
  end

  teardown { teardown_webhook_admin! }

  test "terminal failed notifies once per action in a fifteen minute window" do
    register_action_once(
      "demo.notify_broken",
      BrokenHandler,
      provider: "demo",
      event: "demo.notify_broken",
      policy: { max_retries: 0 }
    )

    capture_notices do
      first = accept_event("evt_notify_broken_1", "demo.notify_broken")
                    .action_attempts.find_by!(action_name: "demo.notify_broken")
      assert_equal "action_failed", RecordingStudioWebhooks::ExecuteActionAttempt.call(first.id).code
      assert_equal "failed", first.reload.status

      second = accept_event("evt_notify_broken_2", "demo.notify_broken")
                     .action_attempts.find_by!(action_name: "demo.notify_broken")
      assert_equal "action_failed", RecordingStudioWebhooks::ExecuteActionAttempt.call(second.id).code
    end

    failed = notices_of(RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED)
    assert_equal 2, failed.size
    assert_equal failed.first.fetch(:idempotency_key), failed.last.fetch(:idempotency_key)
    assert_equal "demo.notify_broken", failed.first.fetch(:params).fetch(:action_name)
    assert_equal RecordingStudioAdmin.screen_path("action_attempts", status: "failed"), failed.first.fetch(:url)
    refute_notice_secrets(failed)
  end

  test "transient retries do not notify" do
    calls = 0
    register_action_once(
      "demo.notify_retry",
      ->(_context) {
        calls += 1
        raise "try again" if calls == 1

        true
      },
      provider: "demo",
      event: "demo.notify_retry",
      policy: { max_retries: 1 }
    )
    attempt = accept_event("evt_notify_retry", "demo.notify_retry")
              .action_attempts.find_by!(action_name: "demo.notify_retry")

    capture_notices do
      result = RecordingStudioWebhooks::ExecuteActionAttempt.call(attempt.id)
      assert_equal "action_retry_scheduled", result.code
    end

    assert_empty notices_of(RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED)
    assert_equal "queued", attempt.reload.status
  end

  test "stuck retries notify from dispatch recovery and dedupe repeated runs" do
    register_action_once(
      "demo.notify_stuck",
      ->(_context) { true },
      provider: "demo",
      event: "demo.notify_stuck",
      policy: { max_retries: 1, retry_backoff: 5, max_retry_backoff: 5 }
    )
    attempt = accept_event("evt_notify_stuck", "demo.notify_stuck")
              .action_attempts.find_by!(action_name: "demo.notify_stuck")
    attempt.update_columns(
      status: "retrying",
      next_attempt_at: 301.seconds.ago,
      last_error: "action_execution_failed"
    )

    capture_notices do
      RecordingStudioWebhooks::DispatchActionAttempt.stub(:call, true) do
        RecordingStudioWebhooks::RecoverActionAttempts.call
        RecordingStudioWebhooks::RecoverActionAttempts.call
      end
    end

    stuck = notices_of(RecordingStudioWebhooks::AdminNotifications::STUCK_RETRIES)
    assert_equal 2, stuck.size

    stuck = notices_of(RecordingStudioWebhooks::AdminNotifications::STUCK_RETRIES)
    assert_operator stuck.size, :>=, 1
    assert_equal stuck.first.fetch(:idempotency_key), stuck.last.fetch(:idempotency_key)
    assert_equal RecordingStudioAdmin.screen_path("action_attempts", stuck: "1"), stuck.first.fetch(:url)
    refute_notice_secrets(stuck)
  end

  test "action_unavailable notifies and action_disabled does not" do
    register_action_once(
      "demo.notify_disabled",
      ->(_context) { true },
      provider: "demo",
      event: "demo.notify_disabled",
      policy: { enabled: false }
    )

    capture_notices do
      disabled = accept_event("evt_notify_disabled", "demo.notify_disabled")
      skipped = disabled.action_attempts.find_by!(action_name: "demo.notify_disabled")
      assert_equal "action_disabled", skipped.last_error
    end
    assert_empty notices_of(RecordingStudioWebhooks::AdminNotifications::ACTION_UNAVAILABLE)

    missing = accept_event("evt_notify_missing", "demo.received").action_attempts.first
    capture_notices do
      RecordingStudioWebhooks.configuration.actions.stub(:fetch, nil) do
        result = RecordingStudioWebhooks::ExecuteActionAttempt.call(missing.id)
        assert_equal "action_unavailable", result.code
      end
    end

    fingerprint_attempt = accept_event("evt_notify_fingerprint", "demo.received").action_attempts.first
    changed = RecordingStudioWebhooks::ActionDefinition.new(
      fingerprint_attempt.action_name,
      ->(_context) { true },
      provider: "demo",
      event: "demo.received"
    )
    capture_notices do
      RecordingStudioWebhooks.configuration.actions.stub(:fetch, changed) do
        result = RecordingStudioWebhooks::ExecuteActionAttempt.call(fingerprint_attempt.id)
        assert_equal "action_unavailable", result.code
      end
    end

    unavailable = notices_of(RecordingStudioWebhooks::AdminNotifications::ACTION_UNAVAILABLE)
    assert_operator unavailable.size, :>=, 1
    assert_equal unavailable.first.fetch(:idempotency_key), unavailable.last.fetch(:idempotency_key)
    assert_equal RecordingStudioAdmin.screen_path("action_attempts"), unavailable.first.fetch(:url)
    refute_notice_secrets(unavailable)
  end

  test "nil screen_path still notifies and missing admin root no-ops" do
    register_action_once(
      "demo.notify_nil_path",
      BrokenHandler,
      provider: "demo",
      event: "demo.notify_nil_path",
      policy: { max_retries: 0 }
    )
    attempt = accept_event("evt_notify_nil_path", "demo.notify_nil_path")
              .action_attempts.find_by!(action_name: "demo.notify_nil_path")

    capture_notices do
      RecordingStudioAdmin.stub(:screen_path, nil) do
        RecordingStudioWebhooks::ExecuteActionAttempt.call(attempt.id)
      end
    end
    failed = notices_of(RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED)
    assert_equal 1, failed.size
    assert_nil failed.first.fetch(:url)

    original = RecordingStudioAccessible.configuration.admin_root_resolver
    RecordingStudioAccessible.configuration.admin_root_resolver = ->(**) {}
    begin
      result = RecordingStudioNotifications.notify_admin(
        notification_type: RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED,
        idempotency_key: "missing-admin-root-#{SecureRandom.uuid}",
        params: { action_name: "demo.notify_nil_path" }
      )
      assert_nil result
    ensure
      RecordingStudioAccessible.configuration.admin_root_resolver = original
    end
  end

  test "a notification error does not change attempt state or retry idempotency" do
    register_action_once(
      "demo.notify_raise",
      BrokenHandler,
      provider: "demo",
      event: "demo.notify_raise",
      policy: { max_retries: 0 }
    )
    attempt = accept_event("evt_notify_raise", "demo.notify_raise")
              .action_attempts.find_by!(action_name: "demo.notify_raise")

    RecordingStudioNotifications.stub(:notify_admin, ->(**) { raise "notify boom" }) do
      result = RecordingStudioWebhooks::ExecuteActionAttempt.call(attempt.id)
      assert_equal "action_failed", result.code
    end

    assert_equal "failed", attempt.reload.status
    retry_result = RecordingStudioWebhooks::ExecuteActionAttempt.call(attempt.id)
    assert_equal "terminal", retry_result.code
    assert_equal "failed", attempt.reload.status
  end

  test "registered types use admin audience and root scope" do
    type = RecordingStudioNotifications.notification_types[RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED]
    assert_equal :admin, type.audience
    assert_equal :root, type.scope
    refute_includes type.sample_params.to_s, "payload"
    refute_includes type.sample_params.to_s, "secret"
  end

  test "registered types group under the Webhook category" do
    keys = [
      RecordingStudioWebhooks::AdminNotifications::ACTION_FAILED,
      RecordingStudioWebhooks::AdminNotifications::STUCK_RETRIES,
      RecordingStudioWebhooks::AdminNotifications::ACTION_UNAVAILABLE
    ]

    keys.each do |key|
      type = RecordingStudioNotifications.notification_types[key]
      assert_equal :webhook, type.category
      assert_equal :admin, type.audience
      label = RecordingStudioNotifications::Copy.t(
        "categories.#{type.category}",
        default: type.category.to_s.titleize
      )
      assert_equal "Webhook", label
    end
  end

  class BrokenHandler
    def initialize(_context); end
  end

  private

  def capture_notices
    RecordingStudioNotifications.stub(:notify_admin, lambda { |**kwargs|
      @notices << kwargs
      nil
    }) { yield }
  end

  def notices_of(type)
    @notices.select { |notice| notice.fetch(:notification_type) == type }
  end

  def refute_notice_secrets(notices)
    blob = notices.to_s
    refute_includes blob, "payload"
    refute_includes blob, "signing_secret"
    refute_includes blob, "rswh_"
    refute_includes blob, "Authorization"
  end

  def accept_event(event_id, event_type)
    token = @endpoint.issue_token!.plaintext_token
    result = RecordingStudioWebhooks::InboundIntake.call(
      token: token,
      raw_payload: JSON.generate(id: event_id, type: event_type, token: "must-not-notify"),
      content_type: "application/json",
      actor: @user
    )
    assert_equal "accepted", result.code, result.code
    @endpoint.inbound_events.find_by!(provider_event_id: event_id)
  end
end
