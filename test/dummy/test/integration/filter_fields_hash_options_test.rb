# frozen_string_literal: true

require "test_helper"

class WebhooksFilterFieldsController < ActionController::Base
  prepend_view_path RecordingStudioWebhooks::Engine.root.join("app/views")
end

class FilterFieldsHashOptionsTest < ActionDispatch::IntegrationTest
  Filter = Struct.new(:key, :type, :value, :options, :param_key, :start_param, :end_param, :preset_param,
                      keyword_init: true)

  test "hash select options render human labels instead of Hash inspect" do
    html = render_filter_fields(
      labeled_filter(
        :viewer,
        values: [
          { value: "all", label: "All views" },
          { "value" => "logged_in", "label" => "Logged-in viewers" }
        ],
        display_label: "Viewer"
      ),
      labeled_filter(:granularity, values: [{ value: "day", label: "Per day" }]),
      labeled_filter(:action_name, values: ["demo.page_created"]),
      labeled_filter(:endpoint, values: ["Billing production endpoint #{'x' * 20}"])
    )
    options = enabled_select_options(html)

    assert_includes options, { label: "All views", value: "all" }
    assert_includes options, { label: "Logged-in viewers", value: "logged_in" }
    assert_includes options, { label: "Per day", value: "day" }
    assert_includes options, { label: "demo.page_created", value: "demo.page_created" }
    endpoint_option = options.find { |option| option[:value].start_with?("Billing production") }
    assert endpoint_option, "expected a truncated endpoint option"
    assert_equal 30, endpoint_option[:label].length
    assert_equal "Billing production endpoint #{'x' * 20}", endpoint_option[:value]
    refute_includes html, "{:value=>"
    refute_includes html, "{:value=&gt;"
    refute_includes html, "Demo.page created"
    assert_includes html, "Viewer"
  end

  private

  def labeled_filter(key, values:, **options)
    Filter.new(
      key: key,
      type: :select,
      value: nil,
      options: options.merge(values: values),
      param_key: key,
      start_param: nil,
      end_param: nil,
      preset_param: nil
    )
  end

  def render_filter_fields(*filters)
    WebhooksFilterFieldsController.renderer.render(
      partial: "recording_studio_admin/screens/filter_fields",
      locals: {
        filters: filters,
        wrapper_class: ""
      }
    )
  end

  def enabled_select_options(html)
    Nokogiri::HTML5.fragment(html).css("option:not([disabled])").map do |option|
      { label: option.text, value: option["value"].to_s }
    end
  end
end
