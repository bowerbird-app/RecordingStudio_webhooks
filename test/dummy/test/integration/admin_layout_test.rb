# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class AdminLayoutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @configuration = RecordingStudioWebhooks.configuration
    @original_layout = @configuration.layout
    @original_authorizer = @configuration.admin_authorizer
    @original_scope = @configuration.admin_recording_scope
    @configuration.layout = nil
    @configuration.admin_authorizer = ->(context) { context.actor&.email == "admin@admin.com" }
    @configuration.admin_recording_scope = ->(_context) { RecordingStudio::Recording.where(trashed_at: nil) }

    @user = User.find_or_create_by!(email: "admin@admin.com") do |user|
      user.password = "Password123!"
      user.password_confirmation = "Password123!"
    end
    workspace = Workspace.create!(name: "Layout #{SecureRandom.hex(4)}")
    recording = RecordingStudio.create_root_recording!(workspace, actor: @user)
    result = RecordingStudioAccessible.bootstrap_owner_access!(recording: recording, actor: @user)
    raise result.error if result.failure?

    sign_in @user
  end

  teardown do
    @configuration.layout = @original_layout
    @configuration.admin_authorizer = @original_authorizer
    @configuration.admin_recording_scope = @original_scope
  end

  test "admin pages inherit the engine layout and render one heading" do
    engine = RecordingStudioWebhooks::ApplicationController
    admin = RecordingStudioWebhooks::Admin::BaseController
    assert_includes engine.included_modules, RecordingStudio::ControllerLayout
    assert_same engine.send(:recording_studio_layout_block), admin.send(:recording_studio_layout_block)
    assert_empty RecordingStudio::Layout.hardcoded_layout_paths(Rails.root)
    assert_empty RecordingStudio::Layout.hardcoded_layout_paths(RecordingStudioWebhooks::Engine.root)

    get "/admin/webhooks/providers"

    assert_response :success
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]
    assert_select "body[data-recording-studio-default-layout]"
    assert_select "h1", count: 1, text: "Providers"
    assert_match(/Close/, response.body)
    assert_operator stylesheet_index("flat_pack/variables"), :<, stylesheet_index("tailwind")
    assert_operator stylesheet_index("flat_pack/application"), :<, stylesheet_index("tailwind")
    assert_operator stylesheet_index("flat_pack/rich_text"), :<, stylesheet_index("tailwind")
  end

  test "a false layout and a named layout replace the shared default" do
    get "/admin/webhooks/endpoints/new"
    assert_response :success
    assert_select "h1", count: 1, text: "New webhook endpoint"

    @configuration.layout = "recording_studio_webhooks/application"
    get "/admin/webhooks/providers"
    assert_response :success
    assert_select "body[data-recording-studio-default-layout]", count: 0
    assert_select "h1", count: 1, text: "Providers"
    assert_select "main.mx-auto.w-full.max-w-6xl.p-6"
    assert_select "main.mx-auto.w-full.max-w-6xl.p-6 > div.flex.flex-col" do
      assert_select "> div.flex.flex-wrap.justify-between" do
        assert_select "> div.flex.flex-wrap.justify-end"
      end
    end
    refute_includes response.body, 'class="mx-auto flex w-full max-w-6xl flex-col gap-6 p-6"'
    refute_includes response.body, "flex items-center justify-between gap-2"
    assert_includes response.body, "gap-[var(--stack-gap-lg)]"
    assert_includes response.body, "justify-between"
    assert_includes response.body, "justify-end"
    assert_includes response.body, "flex flex-wrap"
    assert_operator stylesheet_index("flat_pack/variables"), :<, stylesheet_index("flat_pack/application")

    @configuration.layout = ->(controller:) { controller.action_name == "index" ? false : nil }
    get "/admin/webhooks/providers"
    assert_response :success
    refute_includes response.body, "data-recording-studio-default-layout"
    assert_select "h1", count: 0
  end

  test "engine layout renders top-bar page nav buttons at medium size" do
    html = RecordingStudioWebhooks::Admin::EndpointsController.renderer.render(
      template: "recording_studio_webhooks/admin/endpoints/index",
      layout: "recording_studio_webhooks/application",
      assigns: {
        providers: [],
        endpoints: [],
        selected_provider: nil
      }
    )
    document = Nokogiri::HTML.parse(html)
    new_button = document.css("a.fp-button").find { |node| node.text.strip == "New" }
    close_button = document.at_css("a.fp-button[aria-label='Close']")

    assert new_button, "expected a top-bar New button"
    assert close_button, "expected a top-bar Close button"
    assert_includes new_button["class"], FlatPack::Button::Component::SIZES.fetch(:md)
    refute_includes new_button["class"], FlatPack::Button::Component::SIZES.fetch(:sm)
    assert_includes close_button["class"], FlatPack::Button::Component::ROUND_ICON_ONLY_SIZES.fetch(:md)
    refute_includes close_button["class"], FlatPack::Button::Component::ROUND_ICON_ONLY_SIZES.fetch(:sm)
  end

  private

  def stylesheet_index(name)
    index = response.body.index(%(#{name}))
    assert index, "expected stylesheet #{name}"
    index
  end
end
